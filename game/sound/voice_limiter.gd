class_name VoiceLimiter
extends RefCounted
## Decides whether one more voice may start, and which one has to stop for it.

## From what is missed the least to what must always be heard.
enum Priority { REST, DEATH, HIT, SPECIAL, PLAYER, DANGER }

const BUDGET := 24


class Voice:
	extends RefCounted

	## Something more important needs the room.
	signal silenced

	var id: StringName
	var priority: Priority

	func _init(p_id: StringName, p_priority: Priority) -> void:
		id = p_id
		priority = p_priority


## The oldest one comes first.
var _voices: Array[Voice] = []
var _started_msec: Dictionary[StringName, int] = {}


## Returns nothing when the sound has to stay silent.
func try_start(
	id: StringName, priority: Priority, max_voices: int, gap_msec: int, now_msec: int
) -> Voice:
	if _count(id) >= max_voices:
		return null
	if _started_msec.has(id) and now_msec - _started_msec[id] < gap_msec:
		return null
	var newcomer := Voice.new(id, priority)
	if _voices.size() >= BUDGET and not _make_room_for(newcomer):
		return null
	_voices.append(newcomer)
	_started_msec[id] = now_msec
	return newcomer


func finish(voice: Voice) -> void:
	_voices.erase(voice)


func _count(id: StringName) -> int:
	return _voices.filter(func(voice: Voice) -> bool: return voice.id == id).size()


func _make_room_for(newcomer: Voice) -> bool:
	var least: Voice = null
	for voice in _voices:
		if _may_replace(newcomer, voice) and (least == null or voice.priority < least.priority):
			least = voice
	if least == null:
		return false
	finish(least)
	least.silenced.emit()
	return true


## A warning only ever gives way to a newer one of its own kind.
func _may_replace(newcomer: Voice, voice: Voice) -> bool:
	if voice.priority == Priority.DANGER:
		return voice.id == newcomer.id
	return voice.priority <= newcomer.priority
