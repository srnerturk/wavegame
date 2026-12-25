class_name SplitPlaces
## Finds where a body and its images may stand after it has split.

## From where it stood: far apart, so that a blow can pick one, or closer where the room is small.
const RADII: Array[float] = [2.6, 1.5]
const TURNS := 6
## For narrow places, where no ring fits: it looks this far, and nobody stands closer to another than this.
const SEARCH_RADII: Array[float] = [0.0, 0.95, 1.9, 2.8]
const DIRECTIONS := 12
const NEAREST := 0.9


## Empty when there is no room for all of them.
static func find(body: CharacterBody3D, count: int) -> Array[Vector3]:
	for radius in RADII:
		for turn in TURNS:
			var ring: Array[Vector3] = []
			for i in count:
				var way := _way(TAU / count * (i + float(turn) / TURNS), radius)
				if _is_free(body, way):
					ring.append(body.global_position + way)
			if ring.size() == count:
				return ring
	return _find_scattered(body, count)


static func _find_scattered(body: CharacterBody3D, count: int) -> Array[Vector3]:
	var places: Array[Vector3] = []
	for radius in SEARCH_RADII:
		for i in DIRECTIONS:
			var way := _way(TAU * i / DIRECTIONS, radius)
			var place := body.global_position + way
			var is_apart := places.all(
				func(other: Vector3) -> bool: return other.distance_to(place) >= NEAREST)
			if is_apart and _is_free(body, way):
				places.append(place)
			if places.size() == count:
				return places
	return []


static func _way(angle: float, radius: float) -> Vector3:
	return Ground.to_world(Vector2.from_angle(angle) * radius)


static func _is_free(body: CharacterBody3D, way: Vector3) -> bool:
	return way.is_zero_approx() or not body.test_move(body.global_transform, way)
