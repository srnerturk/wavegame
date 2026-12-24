@abstract
class_name WallProbe
extends RefCounted
## Answers where a straight line on the ground plane first meets a wall.


class Contact:
	extends RefCounted

	var point: Vector2
	var normal: Vector2

	func _init(p_point: Vector2, p_normal: Vector2) -> void:
		point = p_point
		normal = p_normal


## Returns null when there is no wall within the distance.
@abstract func probe(from: Vector2, direction: Vector2, distance: float) -> Contact
