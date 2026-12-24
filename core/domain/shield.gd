class_name Shield
extends RefCounted
## Covers its bearer's front until a finisher shatters it.

const ARC_DEGREES := 120.0

var is_intact: bool:
	get:
		return _is_intact

var _is_intact := true


func blocks(towards_attacker: Vector2, facing: Vector2) -> bool:
	return _is_intact and absf(facing.angle_to(towards_attacker)) <= deg_to_rad(ARC_DEGREES) / 2.0


func shatter() -> void:
	_is_intact = false
