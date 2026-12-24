class_name RingBeam
extends Beam
## The outer band of a circle. Whoever stands well inside it is spared.

var inner_reach: float:
	get:
		return _inner_reach

var _inner_reach: float


func _init(
	p_inner_reach: float, p_reach: float, p_damage: int, p_is_finisher: bool = false
) -> void:
	super(p_reach, p_damage, p_is_finisher)
	_inner_reach = p_inner_reach


func covers(origin: Vector2, _direction: Vector2, target: Vector2, target_radius: float) -> bool:
	var distance := origin.distance_to(target)
	return distance + target_radius >= _inner_reach and distance <= _reach + target_radius


func widened(factor: float) -> Beam:
	return RingBeam.new(_inner_reach * factor, _reach * factor, _damage, _is_finisher)


func lengthened(factor: float) -> Beam:
	return widened(factor)


func forked(_origin: Vector2, _direction: Vector2) -> Array[PlacedBeam]:
	return []


func reflected(_origin: Vector2, _direction: Vector2, _walls: WallProbe) -> PlacedBeam:
	return null


func with_damage(new_damage: int) -> Beam:
	return RingBeam.new(_inner_reach, _reach, new_damage, _is_finisher)


func as_finisher() -> Beam:
	return RingBeam.new(_inner_reach, _reach, _damage, true)
