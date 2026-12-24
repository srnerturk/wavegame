class_name Soundboard
extends Node
## Plays the game's sounds. Everything here runs in real time, because game time bends.

signal played(id: StringName)

const SILENT_DB := -60.0
## Short enough to stop at once, long enough not to click.
const HUSH_SECONDS := 0.03
const SOURCE := &"source"

@export var library: SoundLibrary

var _limiter := VoiceLimiter.new()
var _last_recording: Dictionary[StringName, int] = {}


## Heard the same wherever the listener stands.
func play(id: StringName, boost_db: float = 0.0, pitch: float = 1.0) -> void:
	var entry := library.find(id)
	var voice := _ask_for_voice(entry)
	if voice:
		_start(AudioStreamPlayer.new(), entry, voice, boost_db, pitch)


## Heard from a place, whatever becomes of the one who made the sound.
func play_at(id: StringName, place: Vector3) -> void:
	var entry := library.find(id)
	var voice := _ask_for_voice(entry)
	if voice:
		_start_at(place, entry, voice)


## Heard from where the source stands, for as long as it lives.
func play_from(id: StringName, source: Node3D) -> void:
	var entry := library.find(id)
	var voice := _ask_for_voice(entry)
	if voice == null:
		return
	_start_at(source.global_position, entry, voice).set_meta(SOURCE, source.get_instance_id())
	if not source.tree_exiting.is_connected(hush):
		source.tree_exiting.connect(hush.bind(source))


## Stops whatever is heard from the source.
func hush(source: Node3D) -> void:
	for player in get_children():
		if player.get_meta(SOURCE, 0) == source.get_instance_id():
			_fade(player, HUSH_SECONDS)


func fade_out(seconds: float) -> void:
	for player in get_children():
		_fade(player, seconds)


func _ask_for_voice(entry: SoundEntry) -> VoiceLimiter.Voice:
	return _limiter.try_start(
		entry.id, entry.priority, entry.max_voices, entry.gap_msec, Time.get_ticks_msec())


func _start_at(place: Vector3, entry: SoundEntry, voice: VoiceLimiter.Voice) -> Node:
	var player := AudioStreamPlayer3D.new()
	player.position = place
	player.max_db = 0.0
	_start(player, entry, voice, 0.0, 1.0)
	return player


## Both kinds of players share these properties, but no common type.
func _start(
	player: Node, entry: SoundEntry, voice: VoiceLimiter.Voice, boost_db: float, pitch: float
) -> void:
	player.stream = _pick_recording(entry)
	player.bus = entry.bus
	player.volume_db = entry.volume_db + boost_db
	player.pitch_scale = entry.pitch * pitch * randf_range(1.0 - entry.pitch_share, 1.0 + entry.pitch_share)
	player.finished.connect(player.queue_free)
	player.tree_exiting.connect(_limiter.finish.bind(voice))
	voice.silenced.connect(_fade.bind(player, HUSH_SECONDS))
	add_child(player)
	player.play()
	played.emit(entry.id)


## Never the same one twice in a row.
func _pick_recording(entry: SoundEntry) -> AudioStream:
	var count := entry.recordings.size()
	var index := randi() % count
	if index == _last_recording.get(entry.id, -1):
		index = (index + 1) % count
	_last_recording[entry.id] = index
	return entry.recordings[index]


func _fade(player: Node, seconds: float) -> void:
	var tween := player.create_tween().set_ignore_time_scale(true)
	tween.tween_property(player, "volume_db", SILENT_DB, seconds)
	tween.tween_callback(player.queue_free)
