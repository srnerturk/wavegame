class_name IsoCamera
extends Camera3D
## Follows its target from a fixed isometric angle.

const YAW_DEGREES := 45.0
const PITCH_DEGREES := -35.0
const DISTANCE := 25.0
const FOLLOW_SPEED := 8.0

@export var target: Node3D


func _ready() -> void:
	rotation_degrees = Vector3(PITCH_DEGREES, YAW_DEGREES, 0.0)
	snap()


func _process(delta: float) -> void:
	global_position = global_position.lerp(_desired_position(), 1.0 - exp(-FOLLOW_SPEED * delta))


## Jumps to the target instead of gliding, for when the room changes.
func snap() -> void:
	global_position = _desired_position()


func _desired_position() -> Vector3:
	return target.global_position + global_basis.z * DISTANCE
