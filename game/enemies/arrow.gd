class_name Arrow
extends Threat
## Flies straight until it meets its prey or a wall.

const SPEED := 12.0
## Shot from a terrace it sinks to the ground below, instead of dropping there at the edge.
const SINK_SPEED := 7.0
const HIT_DISTANCE := 0.55
const WALL_LAYER := 1
const HEIGHT := 0.6

var direction := Vector2.RIGHT
var speed := SPEED


func _ready() -> void:
	rotation.y = -direction.angle()
	ToonLook.dress(self)


func _physics_process(delta: float) -> void:
	var step := Ground.to_world(direction * speed * delta)
	if _distance_to_prey() <= HIT_DISTANCE:
		struck_prey.emit()
		queue_free()
	elif _meets_wall(step):
		queue_free()
	else:
		var ground := relief.on_ground(Ground.to_plane(position + step))
		position = ground.max(Vector3(ground.x, position.y - SINK_SPEED * delta, ground.z))


func is_about_to_strike(seconds: float) -> bool:
	var from := Ground.to_plane(global_position)
	var place := Ground.to_plane(prey.global_position)
	var nearest := Geometry2D.get_closest_point_to_segment(
		place, from, from + direction * speed * seconds)
	return nearest.distance_to(place) <= HIT_DISTANCE


func _meets_wall(step: Vector3) -> bool:
	var from := Ground.to_world(Ground.to_plane(global_position), HEIGHT)
	var query := PhysicsRayQueryParameters3D.create(from, from + step, WALL_LAYER)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()
