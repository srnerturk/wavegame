class_name Cooldown
extends RefCounted
## Something that can be used again only after a while.

## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var is_ready: bool:
	get:
		return _seconds_left <= TIME_TOLERANCE

## How far it has returned: 1 when it can be used.
var ratio: float:
	get:
		return 1.0 - _seconds_left / _seconds

var _seconds: float
var _seconds_left := 0.0


func _init(seconds: float) -> void:
	_seconds = seconds


func try_spend() -> bool:
	if not is_ready:
		return false
	_seconds_left = _seconds
	return true


func finish() -> void:
	_seconds_left = 0.0


func tick(delta: float) -> void:
	_seconds_left = maxf(0.0, _seconds_left - delta)
