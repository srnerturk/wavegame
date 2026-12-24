class_name PlacedBeam
extends RefCounted
## A beam with a place and a direction on the ground plane.

var beam: Beam:
	get:
		return _beam

var origin: Vector2:
	get:
		return _origin

var direction: Vector2:
	get:
		return _direction

var _beam: Beam
var _origin: Vector2
var _direction: Vector2


func _init(p_beam: Beam, p_origin: Vector2, p_direction: Vector2) -> void:
	_beam = p_beam
	_origin = p_origin
	_direction = p_direction


func covers(target: Vector2, target_radius: float) -> bool:
	return _beam.covers(_origin, _direction, target, target_radius)


func damage_to(target: Vector2, target_radius: float) -> int:
	return _beam.damage_to(_origin, target, target_radius)
