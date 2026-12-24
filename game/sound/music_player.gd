class_name MusicPlayer
extends Node
## Keeps the dungeon and its music sounding while runs come and go.

signal mood_changed(mood: Mood)

enum Mood { SILENT, CALM, FIGHT }

const SILENT_DB := -60.0

@export var fade_seconds := 1.5

var _mood := Mood.SILENT
var _tween: Tween

@onready var _tracks: Dictionary[Mood, AudioStreamPlayer] = {
	Mood.CALM: $Calm, Mood.FIGHT: $Fight
}


func play(mood: Mood) -> void:
	if mood == _mood:
		return
	_mood = mood
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel().set_ignore_time_scale(true)
	for track_mood in _tracks:
		if track_mood == mood:
			_fade_in(_tracks[track_mood])
		else:
			_fade_out(_tracks[track_mood])
	mood_changed.emit(mood)


func _fade_in(track: AudioStreamPlayer) -> void:
	if not track.playing:
		track.volume_db = SILENT_DB
		track.play()
	_tween.tween_property(track, "volume_db", 0.0, fade_seconds).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)


func _fade_out(track: AudioStreamPlayer) -> void:
	_tween.tween_property(track, "volume_db", SILENT_DB, fade_seconds)
	_tween.tween_callback(track.stop).set_delay(fade_seconds)
