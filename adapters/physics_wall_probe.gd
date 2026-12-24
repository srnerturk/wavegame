class_name PhysicsWallProbe
extends WallProbe
## Finds walls by casting a ray through the 3D physics world at beam height.

const WALL_LAYER := 1
const HEIGHT := 0.6
const DIRECTIONS := 24

var _world: World3D


func _init(world: World3D) -> void:
	_world = world


func probe(from: Vector2, direction: Vector2, distance: float) -> Contact:
	var query := PhysicsRayQueryParameters3D.create(
		Ground.to_world(from, HEIGHT),
		Ground.to_world(from + direction * distance, HEIGHT),
		WALL_LAYER
	)
	var hit := _world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return Contact.new(Ground.to_plane(hit.position), Ground.to_plane(hit.normal).normalized())


## Looks around, then straight at the closest wall it saw.
func nearest(from: Vector2, distance: float) -> Contact:
	var closest: Contact = null
	for i in DIRECTIONS:
		var contact := probe(from, Vector2.from_angle(TAU * i / DIRECTIONS), distance)
		if contact and (closest == null or _is_closer(from, contact, closest)):
			closest = contact
	if closest == null:
		return null
	var straight := probe(from, -closest.normal, distance)
	return straight if straight and _is_closer(from, straight, closest) else closest


func _is_closer(from: Vector2, one: Contact, other: Contact) -> bool:
	return from.distance_squared_to(one.point) < from.distance_squared_to(other.point)
