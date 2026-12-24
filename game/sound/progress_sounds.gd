class_name ProgressSounds
extends RefCounted
## Compares the run with what it was a moment ago, and tells what has to be heard about it.

const COMBO_TIER_UP := &"combo_tier_up"
const SPECIAL_READY := &"special_ready"
const LOW_HEART := &"low_heart"
const DOOR_OPEN := &"door_open"
const RUN_WON := &"run_won"

var _tier := 0
var _was_special_ready := false
var _hearts := 0
var _state := RunSession.State.FIGHTING


func notice(
	tier: int, is_special_ready: bool, hearts: int, state: RunSession.State
) -> Array[StringName]:
	var sounds: Array[StringName] = []
	if tier > _tier:
		sounds.append(COMBO_TIER_UP)
	if is_special_ready and not _was_special_ready:
		sounds.append(SPECIAL_READY)
	if hearts == 1 and _hearts > 1:
		sounds.append(LOW_HEART)
	if state != _state and state == RunSession.State.DOOR_OPEN:
		sounds.append(DOOR_OPEN)
	if state != _state and state == RunSession.State.ENDED and hearts > 0:
		sounds.append(RUN_WON)
	_tier = tier
	_was_special_ready = is_special_ready
	_hearts = hearts
	_state = state
	return sounds
