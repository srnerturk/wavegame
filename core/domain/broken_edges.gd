class_name BrokenEdges
extends RefCounted
## Where the floor ends without a railing, and which blows send somebody over it.

## This close to a gap every blow is enough.
const PUSH_REACH := 1.5
## A throwing blow reaches it from as far as it throws.
const THROW_REACH := 2.8
## How much of a blow has to point out of the room.
const LEAST_OUTWARD_SHARE := 0.35


class Gap:
	var middle: Vector2
	var outward: Vector2
	var width: float

	func _init(p_middle: Vector2, p_outward: Vector2, p_width: float) -> void:
		middle = p_middle
		outward = p_outward
		width = p_width

	func distance_to(place: Vector2) -> float:
		return (middle - place).dot(outward)

	## Beyond it the floor may go on: a pit has gaps on all its sides.
	func is_before(place: Vector2) -> bool:
		return distance_to(place) >= 0.0 and absf((place - middle).dot(outward.orthogonal())) <= width / 2.0


var _gaps: Array[Gap]


func _init(gaps: Array[Gap]) -> void:
	_gaps = gaps


func is_empty() -> bool:
	return _gaps.is_empty()


## From here to the end of the floor.
func distance_from(place: Vector2, outward: Vector2) -> float:
	var nearest := INF
	for gap in _gaps:
		if gap.outward == outward and gap.is_before(place):
			nearest = minf(nearest, gap.distance_to(place))
	return nearest if nearest < INF else 0.0


## From here to the middle of the nearest gap. Zero without one.
func nearest_way_out(place: Vector2) -> Vector2:
	var nearest := Vector2.ZERO
	for gap in _gaps:
		var way := gap.middle - place
		if nearest == Vector2.ZERO or way.length() < nearest.length():
			nearest = way
	return nearest


## The way out for whoever is struck here in this direction. Zero if it stays on the floor.
func way_over(place: Vector2, direction: Vector2, is_thrown: bool) -> Vector2:
	var reach := THROW_REACH if is_thrown else PUSH_REACH
	for gap in _gaps:
		if (
			gap.is_before(place) and gap.distance_to(place) <= reach
			and direction.dot(gap.outward) >= LEAST_OUTWARD_SHARE
		):
			return gap.outward
	return Vector2.ZERO
