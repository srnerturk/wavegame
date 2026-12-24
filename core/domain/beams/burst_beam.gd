class_name BurstBeam
extends Beam
## A full circle of light around the sword.

const FORK_RING_WIDTH := 1.5
const REFLECTED_ARC_DEGREES := 120.0


func _init(p_reach: float, p_damage: int, p_is_finisher: bool = false) -> void:
	super(p_reach, p_damage, p_is_finisher)


func covers(origin: Vector2, _direction: Vector2, target: Vector2, target_radius: float) -> bool:
	return origin.distance_to(target) <= _reach + target_radius


## Wider means that much more ground. The reach alone would grow the circle twice as fast.
func widened(factor: float) -> Beam:
	return BurstBeam.new(_reach * sqrt(factor), _damage, _is_finisher)


func lengthened(factor: float) -> Beam:
	return BurstBeam.new(_reach * factor, _damage, _is_finisher)


func forked(origin: Vector2, direction: Vector2) -> Array[PlacedBeam]:
	var ring := RingBeam.new(_reach, _reach + FORK_RING_WIDTH, halved().damage, _is_finisher)
	return [PlacedBeam.new(ring, origin, direction)]


## A circle points nowhere, so the nearest wall answers with an arc.
func reflected(origin: Vector2, _direction: Vector2, walls: WallProbe) -> PlacedBeam:
	var contact := walls.nearest(origin, _reach)
	if contact == null:
		return null
	var back := ArcBeam.new(_reach, REFLECTED_ARC_DEGREES, halved().damage, _is_finisher)
	return PlacedBeam.new(back, contact.point, contact.normal)


func with_damage(new_damage: int) -> Beam:
	return BurstBeam.new(_reach, new_damage, _is_finisher)


func as_finisher() -> Beam:
	return BurstBeam.new(_reach, _damage, true)
