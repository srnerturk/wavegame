@abstract
class_name WallProbe
extends RefCounted
## Answers where the walls are on the ground plane.


class Contact:
	extends RefCounted

	var point: Vector2
	var normal: Vector2

	func _init(p_point: Vector2, p_normal: Vector2) -> void:
		point = p_point
		normal = p_normal


## The first wall in a direction. Null when there is none within the distance.
@abstract func probe(from: Vector2, direction: Vector2, distance: float) -> Contact


## The closest wall on any side. Null when there is none within the distance.
@abstract func nearest(from: Vector2, distance: float) -> Contact
