class_name Relief
extends RefCounted
## How high the ground is at every place of the plane. The rules never ask: height changes where one
## can walk and what one sees, but not who is hit. It also knows where the ground is frozen.


## A part of the ground that lies higher: a terrace, or stairs when it climbs.
class Rise:
	extends RefCounted

	var area: Rect2
	var height: float
	## The way that leads up. Zero for level ground.
	var climb: Vector2

	func _init(rise_area: Rect2, rise_height: float, climb_direction := Vector2.ZERO) -> void:
		area = rise_area
		height = rise_height
		climb = climb_direction

	func height_at(place: Vector2) -> float:
		if climb.is_zero_approx():
			return height
		var length := absf(climb.dot(area.size))
		return height * clampf(climb.dot(place - area.get_center()) / length + 0.5, 0.0, 1.0)


var is_flat: bool:
	get:
		return _rises.is_empty()

var _rises: Array[Rise]
## The frame around each oval sheet of ice.
var _ice: Array[Rect2]


func _init(rises: Array[Rise] = [], ice: Array[Rect2] = []) -> void:
	_rises = rises
	_ice = ice


func is_icy(place: Vector2) -> bool:
	return _ice.any(func(frame: Rect2) -> bool:
		return ((place - frame.get_center()) / (frame.size / 2.0)).length() <= 1.0)


## Level ground that lies higher than the rest.
func terraces() -> Array[Rect2]:
	var areas: Array[Rect2] = []
	for rise in _rises:
		if rise.climb.is_zero_approx():
			areas.append(rise.area)
	return areas


func height_at(place: Vector2) -> float:
	var highest := 0.0
	for rise in _rises:
		if rise.area.has_point(place):
			highest = maxf(highest, rise.height_at(place))
	return highest


func on_ground(place: Vector2, height := 0.0) -> Vector3:
	return Ground.to_world(place, height_at(place) + height)
