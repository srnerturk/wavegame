class_name Combo
extends RefCounted
## Rewards uninterrupted killing with a rising score multiplier.

const MAX_MULTIPLIER := 10
const KILLS_PER_LEVEL := 5
const IDLE_SECONDS_PER_LEVEL := 4.0
## Lowest multiplier of tiers 1, 2 and 3.
const TIER_THRESHOLDS: Array[int] = [3, 6, 10]

var multiplier: int:
	get:
		return _multiplier

var tier: int:
	get:
		return TIER_THRESHOLDS.filter(func(threshold: int) -> bool: return _multiplier >= threshold).size()

var time_left_ratio: float:
	get:
		return 1.0 - _idle_seconds / IDLE_SECONDS_PER_LEVEL

var _multiplier := 1
var _kills_in_level := 0
var _idle_seconds := 0.0


func register_hit() -> void:
	_idle_seconds = 0.0


func register_kill() -> void:
	_idle_seconds = 0.0
	if _multiplier == MAX_MULTIPLIER:
		return
	_kills_in_level += 1
	if _kills_in_level == KILLS_PER_LEVEL:
		_kills_in_level = 0
		_multiplier += 1


func break_combo() -> void:
	_multiplier = 1
	_kills_in_level = 0
	_idle_seconds = 0.0


func tick(delta: float) -> void:
	_idle_seconds += delta
	while _idle_seconds >= IDLE_SECONDS_PER_LEVEL:
		_idle_seconds -= IDLE_SECONDS_PER_LEVEL
		_kills_in_level = 0
		_multiplier = maxi(1, _multiplier - 1)
