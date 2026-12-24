class_name CounterBlow
extends RefCounted
## The strength a dash at the very last moment lends to the next blow.

## A dash this shortly before the harm lands is perfect.
const LAST_MOMENT_SECONDS := 0.25
## How long the strength waits to be used.
const SECONDS := 3.0
const POWER := 2.0

var is_ready: bool:
	get:
		return _seconds_left > 0.0

var _seconds_left := 0.0


func earn() -> void:
	_seconds_left = SECONDS


func spend() -> void:
	_seconds_left = 0.0


func tick(delta: float) -> void:
	_seconds_left = maxf(0.0, _seconds_left - delta)
