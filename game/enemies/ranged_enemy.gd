@abstract
class_name RangedEnemy
extends Enemy
## Keeps its prey in sight and at a distance.

const WALL_LAYER := 1
const EYE_HEIGHT := 0.6

@export var nearest_distance := 6.0
@export var farthest_distance := 9.0


## Moves into place. Returns whether it can attack from here.
func _take_position(delta: float) -> bool:
	var offset := _offset_to_prey()
	if offset.length() > farthest_distance or not _sees_prey():
		_approach(delta)
		return false
	_turn_towards(offset, delta)
	if offset.length() < nearest_distance:
		_walk(-offset.normalized())
		# With its back to a wall it stands and fights.
		return get_real_velocity().length() < speed * BLOCKED_SPEED_SHARE
	return true


func _sees_prey() -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		Ground.to_world(Ground.to_plane(global_position), EYE_HEIGHT),
		Ground.to_world(Ground.to_plane(prey.global_position), EYE_HEIGHT),
		WALL_LAYER
	)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()
