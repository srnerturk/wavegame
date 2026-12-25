class_name HitNumbers
extends Node3D
## Tells in numbers what every blow did, without burying the fight.

## Blows show no more than this many at once. Points are always told.
const MOST := 12
const BLOW_SIZE := 78
const POINTS_SIZE := 112
const POINTS_SIZE_PER_LEVEL := 5
const CRITICAL_SIZE := 184
const HEIGHT := 1.4
## Neighbours start a little apart, so that they stay readable.
const SCATTER := 0.35

## The number that gathers the bites of the fire on an enemy.
var _burns: Dictionary[int, LeapingNumber] = {}
var _burnt: Dictionary[int, int] = {}


func show_hit(hit: StrikeReport.Hit, place: Vector3, away: Vector2, tier: int, is_critical: bool) -> void:
	if hit.died:
		show_points(hit, place, away, is_critical)
	elif hit.damage <= 0:
		return
	elif hit.source == StrikeReport.Source.BURN:
		_gather_burn(hit, place, away)
	elif is_critical:
		_add(LeapingNumber.create_framed("%d!" % hit.damage, CRITICAL_SIZE, BeamEffect.CRITICAL_CORE, away), place)
	elif get_child_count() < MOST:
		_add(LeapingNumber.create(str(hit.damage), BLOW_SIZE, BeamEffect.rim_color(tier), away), place)


func show_points(hit: StrikeReport.Hit, place: Vector3, away: Vector2, is_critical: bool) -> void:
	var told := "+%d" % hit.points_awarded
	if hit.multiplier > 1:
		told += " ×%d" % hit.multiplier
	var size := CRITICAL_SIZE if is_critical else POINTS_SIZE + POINTS_SIZE_PER_LEVEL * (hit.multiplier - 1)
	var color := BeamEffect.CRITICAL_CORE if is_critical else SpecialEffect.GOLD
	_add(LeapingNumber.create_framed(told, size, color, away), place)


func _gather_burn(hit: StrikeReport.Hit, place: Vector3, away: Vector2) -> void:
	var number: LeapingNumber = _burns.get(hit.enemy_id)
	if number:
		_burnt[hit.enemy_id] += hit.damage
		number.renew(str(_burnt[hit.enemy_id]))
	elif get_child_count() < MOST:
		_burnt[hit.enemy_id] = hit.damage
		number = LeapingNumber.create(str(hit.damage), BLOW_SIZE, SpecialEffect.GOLD, away)
		_add(number, place)
		_burns[hit.enemy_id] = number
		number.tree_exiting.connect(func() -> void: _burns.erase(hit.enemy_id))


func _add(number: LeapingNumber, place: Vector3) -> void:
	number.position = place + Vector3(randf_range(-SCATTER, SCATTER), HEIGHT, randf_range(-SCATTER, SCATTER))
	add_child(number)
