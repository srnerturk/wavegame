class_name HipsTurn
extends SkeletonModifier3D
## Turns the legs under a body that keeps looking ahead.

const BONE := "hips"
const TURNS_PER_SECOND := 14.0

## Radians. Positive is to the body's right.
var wanted := 0.0

var _turn := 0.0


func _process_modification_with_delta(delta: float) -> void:
	_turn = lerp_angle(_turn, wanted, minf(1.0, TURNS_PER_SECOND * delta))
	var skeleton := get_skeleton()
	var bone := skeleton.find_bone(BONE)
	if bone < 0:
		return  # Four-legged bodies have no waist to turn.
	var parent := skeleton.get_bone_global_pose(skeleton.get_bone_parent(bone))
	var around := (parent.basis.inverse() * Vector3.UP).normalized()
	skeleton.set_bone_pose_rotation(
		bone, Quaternion(around, -_turn) * skeleton.get_bone_pose_rotation(bone)
	)
