class_name Dash
extends RefCounted
## A short burst of movement during which the player cannot be hurt.

const ACTIVE_SECONDS := 0.25
const DEFAULT_COOLDOWN_SECONDS := 1.5
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var cooldown_seconds := DEFAULT_COOLDOWN_SECONDS

var is_active: bool:
	get:
		return _seconds_since_start < ACTIVE_SECONDS - TIME_TOLERANCE

## How far it has returned: 1 when it can be used.
var ratio: float:
	get:
		return 1.0 if _is_given_back else minf(1.0, _seconds_since_start / cooldown_seconds)

var _seconds_since_start := INF
var _is_given_back := false


func try_start() -> bool:
	var has_returned := _is_given_back or _seconds_since_start >= cooldown_seconds - TIME_TOLERANCE
	if is_active or not has_returned:
		return false
	_seconds_since_start = 0.0
	_is_given_back = false
	return true


## The next one needs no waiting. One under way goes on to its end.
func give_back() -> void:
	_is_given_back = true


func tick(delta: float) -> void:
	_seconds_since_start += delta
