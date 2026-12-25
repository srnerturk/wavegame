class_name RampartArcher
extends Archer
## Holds the terrace and shoots across the whole yard. It has to be fetched from up there.

const STEP := 0.6


func _take_position(delta: float) -> bool:
	if relief.is_flat:
		return super(delta)
	var offset := _offset_to_prey()
	_turn_towards(offset, delta)
	var away := -offset.normalized()
	if offset.length() < nearest_distance and _stays_up(away):
		_walk(away)
		if get_real_velocity().length() >= speed * BLOCKED_SPEED_SHARE:
			return false
	return _is_way_clear()


func _stays_up(heading: Vector2) -> bool:
	var next := relief.height_at(Ground.to_plane(global_position) + heading * STEP)
	return next >= global_position.y - 0.01
