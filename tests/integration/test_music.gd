extends GutTest
## Music and ambience belong to the whole game, not to one run.

const PLAYER := preload("res://game/sound/music_player.tscn")

var music: MusicPlayer


func before_each() -> void:
	music = PLAYER.instantiate()
	music.fade_seconds = 0.05
	add_child_autofree(music)


func _voice(track: String) -> AudioStreamPlayer:
	return music.get_node(track)


func test_it_outlives_the_scene() -> void:
	assert_not_null(get_tree().root.get_node_or_null("Music"))


func test_the_dungeon_is_always_there() -> void:
	assert_true(_voice("Ambience").playing)
	assert_eq(_voice("Ambience").bus, &"Ambience")


func test_every_track_goes_round() -> void:
	for track: String in ["Ambience", "Calm", "Fight", "RampartsCalm", "RampartsFight",
		"LibraryCalm", "LibraryFight", "PalaceCalm", "PalaceFight", "Golem", "Commander", "Sage", "King"]:
		assert_true((_voice(track).stream as AudioStreamOggVorbis).loop, track)


func test_one_track_makes_way_for_the_other() -> void:
	music.play(MusicPlayer.Mood.CALM)
	music.play(MusicPlayer.Mood.FIGHT)
	await wait_seconds(0.2)
	assert_true(_voice("Fight").playing)
	assert_almost_eq(_voice("Fight").volume_db, 0.0, 0.01)
	assert_false(_voice("Calm").playing)


func test_the_ramparts_have_music_of_their_own() -> void:
	music.play(MusicPlayer.Mood.FIGHT)
	music.play(MusicPlayer.Mood.FIGHT, ChapterCatalog.FROZEN_RAMPARTS)
	await wait_seconds(0.2)
	assert_true(_voice("RampartsFight").playing)
	assert_false(_voice("Fight").playing)
	music.play(MusicPlayer.Mood.CALM, ChapterCatalog.FROZEN_RAMPARTS)
	await wait_seconds(0.2)
	assert_true(_voice("RampartsCalm").playing)
	assert_false(_voice("RampartsFight").playing)


func test_every_chapter_has_its_music() -> void:
	for chapter in ChapterCatalog.all():
		for mood: MusicPlayer.Mood in [
			MusicPlayer.Mood.CALM, MusicPlayer.Mood.FIGHT, MusicPlayer.Mood.BOSS]:
			assert_true(MusicPlayer.TRACKS[chapter.id].has(mood), chapter.id)


func test_no_chapter_borrows_the_music_of_another() -> void:
	var heard: Array[NodePath] = []
	for chapter in ChapterCatalog.all():
		for track: NodePath in MusicPlayer.TRACKS[chapter.id].values():
			assert_does_not_have(heard, track)
			heard.append(track)


func test_the_fight_gives_way_to_the_boss() -> void:
	music.play(MusicPlayer.Mood.FIGHT)
	music.play(MusicPlayer.Mood.BOSS)
	await wait_seconds(0.2)
	assert_true(_voice("Golem").playing)
	assert_false(_voice("Fight").playing)


func test_the_same_mood_does_not_start_over() -> void:
	music.play(MusicPlayer.Mood.FIGHT)
	await wait_seconds(0.2)
	watch_signals(music)
	music.play(MusicPlayer.Mood.FIGHT)
	assert_signal_not_emitted(music, "mood_changed")
	assert_almost_eq(_voice("Fight").volume_db, 0.0, 0.01)
