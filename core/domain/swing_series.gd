class_name SwingSeries
extends RefCounted
## Turns a sword into a rhythm of three swings that ends with a finisher.

const LENGTH := 3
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

var _sword: Sword
var _last_step := 0
var _next_swing := 0
var _seconds_since_swing := INF


func _init(sword: Sword) -> void:
	_sword = sword


func tick(delta: float) -> void:
	_seconds_since_swing += delta


## Returns null while the previous swing is still recovering.
func try_swing(combo_tier: int) -> Beam:
	if _seconds_since_swing < _sword.seconds_per_swing - TIME_TOLERANCE:
		return null
	if _seconds_since_swing >= _sword.seconds_per_swing + PATIENCE_SECONDS - TIME_TOLERANCE:
		_next_swing = 0
	_last_step = _next_swing
	var is_finisher := _last_step == LENGTH - 1
	_next_swing = (_next_swing + 1) % LENGTH
	_seconds_since_swing = 0.0
	return _create_beam(is_finisher, combo_tier)


## The blow of a dash waits for nobody, and the series begins anew after it.
func swing_from_dash(combo_tier: int) -> Beam:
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
