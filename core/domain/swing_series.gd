class_name SwingSeries
extends RefCounted
## Turns a sword into a rhythm of three swings that ends with a finisher.

const LENGTH := 3
const FINISHER_BONUS := 1.5
const WIDTH_BONUS_PER_TIER := 0.1
const MAX_ARC_DEGREES := 240.0
const RESET_SECONDS := 0.8
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var _sword: Sword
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
	if _seconds_since_swing >= RESET_SECONDS - TIME_TOLERANCE:
		_next_swing = 0
	var is_finisher := _next_swing == LENGTH - 1
	_next_swing = (_next_swing + 1) % LENGTH
	_seconds_since_swing = 0.0
	return _create_beam(is_finisher, combo_tier)


func _create_beam(is_finisher: bool, combo_tier: int) -> Beam:
	var bonus := FINISHER_BONUS if is_finisher else 1.0
	var width_bonus := bonus * (1.0 + WIDTH_BONUS_PER_TIER * combo_tier)
	var arc := minf(_sword.arc_degrees * width_bonus, MAX_ARC_DEGREES)
	return Beam.new(_sword.reach, arc, roundi(_sword.damage * bonus), is_finisher)
