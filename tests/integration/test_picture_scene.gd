extends GutTest
## A part of the story told with pictures.

const SCREEN := Vector2(1920, 1080)
const SHOT_SECONDS := 0.6
## A calm reader.
const LETTERS_PER_SECOND := 18.0
const OPENING := preload("res://content/story/opening.tres")
const FIRST_LIGHT := preload("res://content/story/first_light.tres")
const RAMPARTS := preload("res://content/story/ramparts_opening.tres")
const AWAKENING := preload("res://content/story/awakening.tres")
const LIBRARY := preload("res://content/story/library_opening.tres")
const LIGHT_RETURNS := preload("res://content/story/light_returns.tres")
const PALACE := preload("res://content/story/palace_opening.tres")
const SUNRISE := preload("res://content/story/sunrise.tres")
const REELS: Array[StoryReel] = [
	OPENING, FIRST_LIGHT, RAMPARTS, AWAKENING, LIBRARY, LIGHT_RETURNS, PALACE, SUNRISE]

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
		shot.text = "STORY_OPENING_%d" % (i + 1)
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


func test_a_reader_may_go_on_sooner() -> void:
	_tell(_reel(2))
	await wait_process_frames(2)
	scene.advance()
	await wait_process_frames(10)
	assert_signal_not_emitted(scene, "over")
	assert_eq(_subtitle(), "STORY_OPENING_2")
	scene.advance()
	assert_signal_emit_count(scene, "over", 1)


func test_every_line_of_the_story_fits_under_the_picture() -> void:
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	var subtitle: StorySubtitle = load("res://game/cinematics/story_subtitle.tscn").instantiate()
	picture.add_child(subtitle)
	var label: Label = subtitle.get_node("%Text")
	for reel: StoryReel in REELS:
		for shot in reel.shots:
			await _assert_fits(label, shot.text)


func _assert_fits(label: Label, key: String) -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		label.text = key
		await wait_process_frames(2)
		assert_ne(label.tr(key), key, "%s has no text" % key)
		assert_lte(label.get_line_count(), 2, "%s in %s" % [key, language])
		assert_true(Rect2(Vector2.ZERO, SCREEN).encloses(label.get_global_rect()))


func test_the_narrator_may_wait_before_speaking() -> void:
	var reel := _reel(1)
	reel.shots[0].line_delay = SHOT_SECONDS * 0.5
	_tell(reel)
	await wait_process_frames(2)
	assert_eq(_subtitle(), "")
	await wait_seconds(SHOT_SECONDS * 0.6)
	assert_eq(_subtitle(), "STORY_OPENING_1")


## The great blow of each music falls on the second picture.
func test_the_second_picture_comes_with_the_music() -> void:
	assert_almost_eq(OPENING.shots[0].seconds, 6.65, 0.01)
	assert_almost_eq(FIRST_LIGHT.shots[0].seconds, 6.25, 0.01)
	assert_almost_eq(RAMPARTS.shots[0].seconds, 6.0, 0.01)
	assert_almost_eq(AWAKENING.shots[0].seconds, 7.0, 0.01)
	assert_almost_eq(LIBRARY.shots[0].seconds, 6.95, 0.01)
	assert_almost_eq(LIGHT_RETURNS.shots[0].seconds, 7.75, 0.01)


func test_the_opening_of_the_palace_is_as_long_as_its_music() -> void:
	var seconds := 0.0
	for shot in PALACE.shots:
		seconds += shot.seconds
	assert_almost_eq(seconds, PALACE.music.get_length(), 0.1)


func test_every_part_of_the_story_has_pictures_and_music_of_its_own() -> void:
	var seen: Array[Resource] = []
	for reel: StoryReel in REELS:
		# The music of the last scene goes on under the pictures of the sunrise.
		assert_eq(reel.music == null, reel == SUNRISE)
		if reel.music:
			assert_does_not_have(seen, reel.music)
			seen.append(reel.music)
		for shot in reel.shots:
			assert_does_not_have(seen, shot.picture, shot.text)
			seen.append(shot.picture)


## A mouth or a sun at the edge would be cut off when the camera comes closer. Measured in shares of the picture.
func test_the_camera_never_cuts_off_what_matters() -> void:
	var all_that_matters: Array = [
		[PALACE.shots[0], Rect2(0.54, 0.04, 0.13, 0.22)],
		[PALACE.shots[1], Rect2(0.41, 0.15, 0.17, 0.62)],
		[PALACE.shots[2], Rect2(0.41, 0.03, 0.15, 0.9)],
		[SUNRISE.shots[0], Rect2(0.52, 0.05, 0.14, 0.27)],
		[SUNRISE.shots[0], Rect2(0.18, 0.74, 0.08, 0.1)],
		[SUNRISE.shots[1], Rect2(0.39, 0.1, 0.1, 0.22)],
		[SUNRISE.shots[1], Rect2(0.63, 0.35, 0.16, 0.3)],
	]
	for one: Array in all_that_matters:
		var shot: StoryShot = one[0]
		for zoom: float in [shot.zoom_from, shot.zoom_to]:
			var from := shot.focus + ((one[1] as Rect2).position - shot.focus) * zoom
			assert_true(Rect2(0, 0, 1, 1).encloses(Rect2(from, (one[1] as Rect2).size * zoom)), shot.text)


func test_the_words_make_way_when_the_last_picture_is_over() -> void:
	_tell(_reel(1))
	await wait_process_frames(2)
	scene.advance()
	assert_signal_emit_count(scene, "over", 1)
	await wait_seconds(StorySubtitle.FADE_SECONDS + 0.1)
	assert_eq((scene.get_node("%Subtitle") as Control).modulate.a, 0.0)
	assert_true((scene.get_node("%Pictures").get_child(-1) as Control).is_visible_in_tree(), "but it stays")


func test_there_is_time_to_read_every_picture() -> void:
	for reel: StoryReel in REELS:
		for shot in reel.shots:
			for language in Settings.LANGUAGES:
				var text := String(TranslationServer.get_translation_object(language).get_message(shot.text))
				assert_gte(shot.seconds - shot.line_delay, text.length() / LETTERS_PER_SECOND, shot.text)
