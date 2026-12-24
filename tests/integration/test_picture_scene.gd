extends GutTest
## A part of the story told with pictures.

const SCREEN := Vector2(1920, 1080)
const SHOT_SECONDS := 0.6
const OPENING := preload("res://content/story/opening.tres")
const FIRST_LIGHT := preload("res://content/story/first_light.tres")
const RAMPARTS := preload("res://content/story/ramparts_opening.tres")
const AWAKENING := preload("res://content/story/awakening.tres")
const REELS: Array[StoryReel] = [OPENING, FIRST_LIGHT, RAMPARTS, AWAKENING]

var scene: PictureScene

var _language := TranslationServer.get_locale()


func before_each() -> void:
	scene = load("res://game/cinematics/picture_scene.tscn").instantiate()
	watch_signals(scene)


func after_each() -> void:
	TranslationServer.set_locale(_language)


func _reel(shots: int) -> StoryReel:
	var reel := StoryReel.new()
	for i in shots:
		var shot := StoryShot.new()
		shot.picture = PlaceholderTexture2D.new()
		shot.seconds = SHOT_SECONDS
		shot.line = StoryLine.new()
		shot.line.text = "STORY_OPENING_%d" % (i + 1)
		reel.shots.append(shot)
	return reel


func _tell(reel: StoryReel) -> void:
	scene.reel = reel
	add_child_autoqfree(scene)


func _subtitle() -> String:
	return (scene.get_node("%Subtitle/%Text") as Label).text


func test_it_shows_one_picture_after_another_and_then_it_is_over() -> void:
	_tell(_reel(2))
	await wait_process_frames(2)
	assert_eq(_subtitle(), "STORY_OPENING_1")
	await wait_seconds(SHOT_SECONDS * 1.2)
	assert_eq(_subtitle(), "STORY_OPENING_2")
	assert_signal_not_emitted(scene, "over")
	await wait_seconds(SHOT_SECONDS)
	assert_signal_emit_count(scene, "over", 1)


func test_every_picture_fills_the_whole_screen() -> void:
	var screen := SubViewport.new()
	screen.size = SCREEN
	add_child_autofree(screen)
	scene.reel = OPENING
	screen.add_child(scene)
	await wait_seconds(OPENING.shots[0].fade_seconds + 0.3)
	var picture: TextureRect = scene.get_node("%Pictures").get_child(0)
	assert_eq(picture.size, SCREEN)
	assert_true(picture.get_global_rect().grow(1.0).encloses(Rect2(Vector2.ZERO, SCREEN)))
	assert_true(picture.is_visible_in_tree())
	assert_almost_eq(picture.modulate.a, 1.0, 0.01)
	assert_eq(picture.texture.get_size(), Vector2(2304, 1296))


func test_it_stands_still_while_the_game_is_paused() -> void:
	_tell(_reel(1))
	get_tree().paused = true
	# GUT's own waiting would be paused as well.
	await get_tree().create_timer(SHOT_SECONDS * 2.0).timeout
	get_tree().paused = false
	assert_signal_not_emitted(scene, "over")


func test_nothing_of_it_stays_once_it_has_left() -> void:
	_tell(_reel(2))
	scene.leave()
	await wait_seconds(PictureScene.LEAVE_SECONDS + 0.2)
	assert_false(is_instance_valid(scene))


func test_the_narrator_speaks_the_language_of_the_player() -> void:
	var before := Preferences.settings.language
	var reel := _reel(1)
	for language in Settings.LANGUAGES:
		reel.shots[0].line.voices[language] = AudioStreamWAV.new()
	Preferences.settings.language = "tr"
	_tell(reel)
	await wait_process_frames(2)
	var voice: AudioStreamPlayer = scene.get_node("%Subtitle/Voice")
	assert_same(voice.stream, reel.shots[0].line.voices["tr"])
	Preferences.settings.language = before


func test_every_line_of_the_story_fits_under_the_picture() -> void:
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	var subtitle: StorySubtitle = load("res://game/cinematics/story_subtitle.tscn").instantiate()
	picture.add_child(subtitle)
	var label: Label = subtitle.get_node("%Text")
	for reel: StoryReel in REELS:
		for shot in reel.shots:
			await _assert_fits(label, shot.line.text)
	for line: StoryLine in [GolemRising.LINE, CommanderRising.LINE]:
		await _assert_fits(label, line.text)


func _assert_fits(label: Label, key: String) -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		label.text = key
		await wait_process_frames(2)
		assert_ne(label.tr(key), key, "%s has no text" % key)
		assert_eq(label.get_line_count(), 1, "%s in %s" % [key, language])
		assert_true(Rect2(Vector2.ZERO, SCREEN).encloses(label.get_global_rect()))


func test_the_narrator_may_wait_before_speaking() -> void:
	var reel := _reel(1)
	reel.shots[0].line_delay = SHOT_SECONDS * 0.5
	_tell(reel)
	await wait_process_frames(2)
	assert_eq(_subtitle(), "")
	await wait_seconds(SHOT_SECONDS * 0.6)
	assert_eq(_subtitle(), "STORY_OPENING_1")


## The great blow of each music falls on a new picture.
func test_the_pictures_change_with_the_music() -> void:
	assert_almost_eq(OPENING.shots[0].seconds, 6.65, 0.01)
	assert_almost_eq(OPENING.seconds(), 16.25, 0.01)
	assert_almost_eq(FIRST_LIGHT.shots[0].seconds, 6.25, 0.01)
	assert_almost_eq(FIRST_LIGHT.seconds(), 10.75, 0.01)
	assert_almost_eq(RAMPARTS.shots[0].seconds, 6.0, 0.01)
	assert_almost_eq(AWAKENING.shots[0].seconds, 7.0, 0.01)
	for reel: StoryReel in REELS:
		assert_gte(reel.music.get_length(), reel.seconds())


func test_the_narrator_finishes_before_the_next_picture() -> void:
	for reel: StoryReel in REELS:
		for shot in reel.shots:
			for language in Settings.LANGUAGES:
				assert_lt(shot.line_delay + shot.line.voices[language].get_length(), shot.seconds, shot.line.text)
	for language in Settings.LANGUAGES:
		assert_lt(GolemRising.LINE.voices[language].get_length(), GolemRising.CRACK_SECONDS + 0.5)
		assert_lt(
			CommanderRising.GATE_SECONDS + CommanderRising.LINE.voices[language].get_length(),
			CommanderRising.SECONDS_UNTIL_RISE)
