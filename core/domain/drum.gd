class_name Drum
extends RefCounted
## The shots a weapon holds until it has to be loaded again. Nothing but time loads it.

## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var left: int:
	get:
		return _left

## The last shot has to die away first.
var is_reloading: bool:
	get:
		return _left == 0 and _recovering_seconds <= TIME_TOLERANCE

## How far it is loaded: 1 while a shot is left.
var ratio: float:
	get:
		return 1.0 if _left > 0 else 1.0 - _loading_seconds / _reload_seconds

var _shots: int
var _reload_seconds: float
var _left: int
var _recovering_seconds := 0.0
var _loading_seconds := 0.0


func _init(shots: int, reload_seconds: float) -> void:
	_shots = shots
	_reload_seconds = reload_seconds
	_left = shots


## Takes that many out. After the last one it needs a moment, and then it is loaded.
func spend(count: int, recovery_seconds: float) -> void:
	_left -= count
	if _left == 0:
		_recovering_seconds = recovery_seconds
		_loading_seconds = _reload_seconds


func refill() -> void:
	_left = _shots


func tick(delta: float, loading_speed: float) -> void:
	if _left > 0:
		return
	var recovered := minf(delta, _recovering_seconds)
	_recovering_seconds -= recovered
	_loading_seconds -= (delta - recovered) * loading_speed
	if _loading_seconds <= TIME_TOLERANCE:
		refill()
