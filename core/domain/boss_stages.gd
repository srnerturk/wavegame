class_name BossStages
extends RefCounted
## A boss grows more dangerous as it weakens. While it enters or changes, nothing harms it.

const CHANGE_SECONDS := 1.0
## Share of its health at which stages 2 and 3 begin.
const THRESHOLDS: Array[float] = [0.6, 0.25]
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var current: int:
	get:
		return _current

var is_changing: bool:
	get:
		return _changing_seconds > TIME_TOLERANCE

var _current := 1
var _changing_seconds := CHANGE_SECONDS


func weakened_to(health_ratio: float) -> void:
	var stage := 1 + THRESHOLDS.filter(
		func(threshold: float) -> bool: return health_ratio <= threshold).size()
	if stage > _current:
		_current = stage
		_changing_seconds = CHANGE_SECONDS


func tick(delta: float) -> void:
	_changing_seconds = maxf(0.0, _changing_seconds - delta)
