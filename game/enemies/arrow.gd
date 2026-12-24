class_name Arrow
extends Threat
## Flies straight until it meets its prey or a wall.

const SPEED := 12.0
const HIT_DISTANCE := 0.55
const WALL_LAYER := 1
const HEIGHT := 0.6

var direction := Vector2.RIGHT


func _ready() -> void:
	rotation.y = -direction.angle()
	ToonLook.dress(self)


func _physics_process(delta: float) -> void:
	var step := Ground.to_world(direction * SPEED * delta)
	if _distance_to_prey() <= HIT_DISTANCE:
		struck_prey.emit()
		queue_free()
	elif _meets_wall(step):
		queue_free()
	else:
		position = relief.on_ground(Ground.to_plane(position + step))


func is_about_to_strike(seconds: float) -> bool:
	var from := Ground.to_plane(global_position)
	var place := Ground.to_plane(prey.global_position)
	var nearest := Geometry2D.get_closest_point_to_segment(
		place, from, from + direction * SPEED * seconds)
	return nearest.distance_to(place) <= HIT_DISTANCE


func _meets_wall(step: Vector3) -> bool:
	var from := Ground.to_world(Ground.to_plane(global_position), HEIGHT)
	var query := PhysicsRayQueryParameters3D.create(from, from + step, WALL_LAYER)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()
