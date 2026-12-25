class_name MusicPlayer
extends Node
## Keeps the dungeon and its music sounding while runs come and go.

signal mood_changed(mood: Mood)

enum Mood { SILENT, CALM, FIGHT, BOSS }

const SILENT_DB := -60.0

## The names of the players below, by chapter.
const TRACKS: Dictionary[StringName, Dictionary] = {
	ChapterCatalog.FADING_CATHEDRAL: {
		Mood.CALM: ^"Calm", Mood.FIGHT: ^"Fight", Mood.BOSS: ^"Golem"},
	ChapterCatalog.FROZEN_RAMPARTS: {
		Mood.CALM: ^"RampartsCalm", Mood.FIGHT: ^"RampartsFight", Mood.BOSS: ^"Commander"},
	# The palace borrows this music until it has its own.
	ChapterCatalog.BROKEN_PALACE: {
		Mood.CALM: ^"Calm", Mood.FIGHT: ^"Fight", Mood.BOSS: ^"Golem"},
	ChapterCatalog.SUNKEN_LIBRARY: {
		Mood.CALM: ^"LibraryCalm", Mood.FIGHT: ^"LibraryFight", Mood.BOSS: ^"Sage"},
}

@export var fade_seconds := 1.5

## Null while no music plays.
var _track: AudioStreamPlayer
var _tween: Tween


func play(mood: Mood, chapter := ChapterCatalog.FADING_CATHEDRAL) -> void:
	var wanted: AudioStreamPlayer = null if mood == Mood.SILENT else get_node(TRACKS[chapter][mood])
	if wanted == _track:
		return
	_track = wanted
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel().set_ignore_time_scale(true)
	for tracks: Dictionary in TRACKS.values():
		for path: NodePath in tracks.values():
			var track: AudioStreamPlayer = get_node(path)
			if track == wanted:
				_fade_in(track)
			else:
				_fade_out(track)
	mood_changed.emit(mood)


func _fade_in(track: AudioStreamPlayer) -> void:
	if not track.playing:
		track.volume_db = SILENT_DB
		track.play()
	_tween.tween_property(track, "volume_db", 0.0, fade_seconds).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)


func _fade_out(track: AudioStreamPlayer) -> void:
	_tween.tween_property(track, "volume_db", SILENT_DB, fade_seconds)
	_tween.tween_callback(track.stop).set_delay(fade_seconds)
