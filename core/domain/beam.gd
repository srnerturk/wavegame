class_name Beam
extends RefCounted
## The arc of light released by one swing. It is the attack itself: whatever it covers is hit.

var reach: float:
	get:
		return _reach

var arc_degrees: float:
	get:
		return _arc_degrees

var damage: int:
	get:
		return _damage

var is_finisher: bool:
	get:
		return _is_finisher

var _reach: float
var _arc_degrees: float
var _damage: int
var _is_finisher: bool


func _init(p_reach: float, p_arc_degrees: float, p_damage: int, p_is_finisher: bool) -> void:
	_reach = p_reach
	_arc_degrees = p_arc_degrees
	_damage = p_damage
	_is_finisher = p_is_finisher


## Positions are on the ground plane. A target counts as covered when any part of its body is.
func covers(origin: Vector2, direction: Vector2, target: Vector2, target_radius: float) -> bool:
	var offset := target - origin
	var distance := offset.length()
	if distance <= target_radius:
		return true
	if distance > _reach + target_radius:
		return false
	var body_angle := asin(target_radius / distance)
	return absf(direction.angle_to(offset)) <= deg_to_rad(_arc_degrees) / 2.0 + body_angle


func with_reach(new_reach: float) -> Beam:
	return Beam.new(new_reach, _arc_degrees, _damage, _is_finisher)


func with_arc(new_arc_degrees: float) -> Beam:
	return Beam.new(_reach, new_arc_degrees, _damage, _is_finisher)


## The weaker beam that items derive from the sword's own.
func halved() -> Beam:
	return Beam.new(_reach, _arc_degrees, roundi(_damage / 2.0), _is_finisher)
