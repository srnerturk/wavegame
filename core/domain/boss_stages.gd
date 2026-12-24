class_name BossStages
extends RefCounted
## A boss grows more dangerous as it weakens. While it enters or changes, nothing harms it.

const CHANGE_SECONDS := 1.0
## From its fall until it stands again.
const RISE_SECONDS := 3.0
## Share of its health at which stages 2 and 3 begin, unless a boss has its own.
const THRESHOLDS: Array[float] = [0.6, 0.25]
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var current: int:
	get:
		return _current

var is_changing: bool:
	get:
		return _changing_seconds > TIME_TOLERANCE

var thresholds: Array[float]:
	get:
		return _thresholds

var _thresholds: Array[float]
var _current := 1
var _changing_seconds := CHANGE_SECONDS


func _init(p_thresholds: Array[float] = THRESHOLDS) -> void:
	_thresholds = p_thresholds


func weakened_to(health_ratio: float) -> void:
	var stage := 1 + _thresholds.filter(
		func(threshold: float) -> bool: return health_ratio <= threshold).size()
	if stage > _current:
		_current = stage
		_changing_seconds = CHANGE_SECONDS


## It has fallen, and gets up for one more stage.
func rise() -> void:
	_current = _thresholds.size() + 2
	_changing_seconds = RISE_SECONDS


func tick(delta: float) -> void:
	_changing_seconds = maxf(0.0, _changing_seconds - delta)
