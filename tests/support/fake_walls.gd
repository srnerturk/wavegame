class_name FakeWalls
extends WallProbe
## A single straight wall, or none at all.

var _point: Vector2
var _normal := Vector2.ZERO


static func none() -> FakeWalls:
	return FakeWalls.new()


static func at(point: Vector2, normal: Vector2) -> FakeWalls:
	var walls := FakeWalls.new()
	walls._point = point
	walls._normal = normal
	return walls


func probe(from: Vector2, direction: Vector2, distance: float) -> Contact:
	var approach := -direction.dot(_normal)
	if approach <= 0.0:
		return null
	var travel := (from - _point).dot(_normal) / approach
	return Contact.new(from + direction * travel, _normal) if travel <= distance else null


func nearest(from: Vector2, distance: float) -> Contact:
	return null if _normal == Vector2.ZERO else probe(from, -_normal, distance)
