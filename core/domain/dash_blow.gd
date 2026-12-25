class_name DashBlow
extends RefCounted
## The one blow that a dash carries along. It waits only a moment after the dash.

const PATIENCE_SECONDS := 0.2
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var _seconds_left := 0.0


func dash_began() -> void:
	_seconds_left = Dash.ACTIVE_SECONDS + PATIENCE_SECONDS


func tick(delta: float) -> void:
	_seconds_left = maxf(0.0, _seconds_left - delta)


func try_spend() -> bool:
	var was_waiting := _seconds_left > TIME_TOLERANCE
	_seconds_left = 0.0
	return was_waiting
