class_name PoseCarry
extends SkeletonModifier3D
## Carries a body from the pose it is in to the one it is asked for, so that no action begins with a jump.
## What is left of the old pose fades away, while the new action already plays at full speed.

const SECONDS := 0.07

## The pose that was drawn last, before anything else bends it.
var _turns: Array[Quaternion] = []
var _places: PackedVector3Array = []
## How far that pose was from the one that was asked for.
var _turns_left: Array[Quaternion] = []
var _places_left: PackedVector3Array = []
var _share := 0.0
var _is_starting := false


## Call it whenever the pose is about to change at once.
func begin() -> void:
	_is_starting = not _turns.is_empty()


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	var bones := skeleton.get_bone_count()
	if _is_starting:
		_is_starting = false
		_share = 1.0
		_remember_what_is_left(skeleton)
	else:
		_share = maxf(0.0, _share - delta / SECONDS)
	_turns.resize(bones)
	_places.resize(bones)
	var weight := smoothstep(0.0, 1.0, _share)
	for bone in bones:
		_turns[bone] = skeleton.get_bone_pose_rotation(bone)
		_places[bone] = skeleton.get_bone_pose_position(bone)
		if weight == 0.0:
			continue
		_turns[bone] = Quaternion.IDENTITY.slerp(_turns_left[bone], weight) * _turns[bone]
		_places[bone] += _places_left[bone] * weight
		skeleton.set_bone_pose_rotation(bone, _turns[bone])
		skeleton.set_bone_pose_position(bone, _places[bone])


func _remember_what_is_left(skeleton: Skeleton3D) -> void:
	_turns_left.resize(_turns.size())
	_places_left.resize(_places.size())
	for bone in _turns.size():
		_turns_left[bone] = _turns[bone] * skeleton.get_bone_pose_rotation(bone).inverse()
		_places_left[bone] = _places[bone] - skeleton.get_bone_pose_position(bone)
