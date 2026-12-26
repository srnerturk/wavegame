class_name SwingSeries
extends RefCounted
## Turns a weapon into a rhythm of swings that ends with a finisher.

const FINISHER_BONUS := 1.5
const WIDTH_BONUS_PER_TIER := 0.1
const DASH_BONUS := 1.5
const DASH_REACH := 1.25
## How long after recovering the series still waits for its next swing.
const PATIENCE_SECONDS := 0.4
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

## Which blow of the series fell last, from 0.
var last_step: int:
	get:
		return _last_step

var shots_left: int:
	get:
		return _drum.left if _drum else 0

var is_reloading: bool:
	get:
		return _drum != null and _drum.is_reloading

## How far it is loaded.
var load_ratio: float:
	get:
		return _drum.ratio if _drum else 1.0

var _sword: Sword
## Null for a weapon that never has to be loaded.
var _drum: Drum
var _last_step := 0
var _next_swing := 0
var _seconds_since_swing := INF


func _init(sword: Sword) -> void:
	_sword = sword
	if sword.has_to_be_loaded:
		_drum = Drum.new(sword.series_length, sword.reload_seconds)


func tick(delta: float, loading_speed := 1.0) -> void:
	_seconds_since_swing += delta
	if _drum:
		_drum.tick(delta, loading_speed)


## Takes everything out of the drum, and returns how many shots that were.
func empty() -> int:
	var shots := shots_left
	if shots > 0:
		_drum.spend(shots, _sword.seconds_per_swing)
	return shots


func refill() -> void:
	if _drum:
		_drum.refill()


## Returns null while the previous swing is still recovering, and while no shot is left.
func try_swing(combo_tier: int) -> Beam:
	if _seconds_since_swing < _sword.seconds_per_swing - TIME_TOLERANCE:
		return null
	if _drum:
		if _drum.left == 0:
			return null
		_next_swing = _sword.series_length - _drum.left
		_drum.spend(1, _sword.seconds_per_swing)
	elif _seconds_since_swing >= _sword.seconds_per_swing + PATIENCE_SECONDS - TIME_TOLERANCE:
		_next_swing = 0
	_last_step = _next_swing
	var is_finisher := _last_step == _sword.series_length - 1
	_next_swing = (_next_swing + 1) % _sword.series_length
	_seconds_since_swing = 0.0
	return _create_beam(is_finisher, combo_tier)


## The blow of a dash waits for nobody, and the series begins anew after it. A shot out of a dash is one of
## the drum: without any left there is none.
func swing_from_dash(combo_tier: int) -> Beam:
	if _drum:
		if _drum.left == 0:
			return null
		_drum.spend(1, _sword.seconds_per_swing)
	_last_step = 0
	_next_swing = 0
	_seconds_since_swing = 0.0
	var beam := _sword.beam.widened(1.0 + WIDTH_BONUS_PER_TIER * combo_tier).lengthened(DASH_REACH)
	return beam.with_damage(roundi(beam.damage * DASH_BONUS))


func _create_beam(is_finisher: bool, combo_tier: int) -> Beam:
	var bonus := FINISHER_BONUS if is_finisher else 1.0
	var beam := _sword.beam.widened(bonus * (1.0 + WIDTH_BONUS_PER_TIER * combo_tier))
	beam = beam.with_damage(roundi(beam.damage * bonus))
	return beam.as_finisher() if is_finisher else beam
