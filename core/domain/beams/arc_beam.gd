class_name ArcBeam
extends Beam
## A slice of a circle in front of the sword.

const MAX_ARC_DEGREES := 240.0
const FORK_ARC_DEGREES := 40.0

var arc_degrees: float:
	get:
		return _arc_degrees

var _arc_degrees: float


func _init(
	p_reach: float, p_arc_degrees: float, p_damage: int, p_is_finisher: bool = false
) -> void:
	super(p_reach, p_damage, p_is_finisher)
	_arc_degrees = p_arc_degrees


func covers(origin: Vector2, direction: Vector2, target: Vector2, target_radius: float) -> bool:
	var offset := target - origin
	var distance := offset.length()
	if distance <= target_radius:
		return true
	if distance > _reach + target_radius:
		return false
	var body_angle := asin(target_radius / distance)
	return absf(direction.angle_to(offset)) <= deg_to_rad(_arc_degrees) / 2.0 + body_angle


func widened(factor: float) -> Beam:
	var arc := minf(_arc_degrees * factor, MAX_ARC_DEGREES)
	return _reshaped(_reach, arc, _damage, _is_finisher)


func lengthened(factor: float) -> Beam:
	return _reshaped(_reach * factor, _arc_degrees, _damage, _is_finisher)


func forked(origin: Vector2, direction: Vector2) -> Array[PlacedBeam]:
	var side := ArcBeam.new(_reach, FORK_ARC_DEGREES, halved().damage, _is_finisher)
	var turn := deg_to_rad((_arc_degrees + FORK_ARC_DEGREES) / 2.0)
	return [
		PlacedBeam.new(side, origin, direction.rotated(-turn)),
		PlacedBeam.new(side, origin, direction.rotated(turn)),
	]


func reflected(origin: Vector2, direction: Vector2, walls: WallProbe) -> PlacedBeam:
	var contact := walls.probe(origin, direction, _reach)
	if contact == null:
		return null
	return PlacedBeam.new(halved(), contact.point, direction.bounce(contact.normal))


func with_damage(new_damage: int) -> Beam:
	return _reshaped(_reach, _arc_degrees, new_damage, _is_finisher)


func as_finisher() -> Beam:
	return _reshaped(_reach, _arc_degrees, _damage, true)


## Another one of its own kind.
func _reshaped(new_reach: float, new_arc: float, new_damage: int, finishes: bool) -> ArcBeam:
	return ArcBeam.new(new_reach, new_arc, new_damage, finishes)
