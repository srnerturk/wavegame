class_name StrikeCooldown
extends RefCounted
## Lets something that always hurts strike the same target only now and then.

## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var _cooldown_seconds: float
var _seconds_left: Dictionary[int, float] = {}


func _init(cooldown_seconds: float) -> void:
	_cooldown_seconds = cooldown_seconds


func tick(delta: float) -> void:
	for id: int in _seconds_left.keys():
		_seconds_left[id] -= delta
		if _seconds_left[id] <= TIME_TOLERANCE:
			_seconds_left.erase(id)


func try_strike(target_id: int) -> bool:
	if _seconds_left.has(target_id):
		return false
	_seconds_left[target_id] = _cooldown_seconds
	return true
