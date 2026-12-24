extends GutTest
## The body does what the scenes tell it to, whatever model is inside.

const KNIGHT := preload("res://content/models/knight.glb")
const DAWN := preload("res://content/models/swords/dawn.glb")

var body: CharacterModel


func before_each() -> void:
	body = CharacterModel.new()
	body.model = KNIGHT
	add_child_autofree(body)
	await wait_process_frames(2)


func test_runs_when_it_moves_and_rests_when_it_stops() -> void:
	var still := _pose("thigh.L")
	body.move(Vector2.RIGHT)
	await wait_seconds(0.25)
	assert_gt(_most_change(still, await _poses("thigh.L")), 0.3)
	body.move(Vector2.ZERO)
	await wait_seconds(0.4)
	assert_lt(_pose("thigh.L").angle_to(still), 0.15)


func test_an_action_ends_by_itself() -> void:
	body.play(&"slash_left")
	await wait_process_frames(3)
	assert_true(body.is_playing(&"slash_left"))
	await wait_seconds(0.6)
	assert_false(body.is_playing(&"slash_left"))


func test_a_new_action_cuts_off_the_last_one() -> void:
	body.play(&"slash_left")
	await wait_process_frames(3)
	body.play(&"dash")
	await wait_process_frames(3)
	assert_false(body.is_playing(&"slash_left"))
	assert_true(body.is_playing(&"dash"))


func test_swinging_moves_the_sword_arm_but_not_the_legs() -> void:
	var arm := _pose("upper_arm.R")
	var leg := _pose("thigh.L")
	body.play(&"slash_left")
	await wait_seconds(0.08)
	assert_gt(_pose("upper_arm.R").angle_to(arm), 0.3)
	assert_lt(_pose("thigh.L").angle_to(leg), 0.1)


func test_strafing_turns_the_legs_and_not_the_chest() -> void:
	var legs := [_marker("thigh.R"), _marker("thigh.L")]
	var arms := [_marker("upper_arm.R"), _marker("upper_arm.L")]
	body.move(Vector2.DOWN)
	await wait_seconds(0.4)
	var sideways := _side_of(legs[0], legs[1])
	assert_almost_eq(-sideways, sin(Stride.MOST_TURN), 0.2, "legs")
	assert_lt(absf(_side_of(arms[0], arms[1])), 0.35, "chest")


func test_holds_one_thing_at_a_time() -> void:
	body.hold(DAWN)
	body.hold(DAWN)
	await wait_process_frames(2)
	var held := 0
	for hand: BoneAttachment3D in _skeleton().find_children("*", "BoneAttachment3D", false, false):
		held += hand.get_child_count()
	assert_eq(held, 1)


## How far the line between two bones has turned ahead or back, from 0 to 1.
func _side_of(right: Node3D, left: Node3D) -> float:
	return (right.global_position - left.global_position).normalized().x


## Follows a bone as it is drawn, with the turned hips included.
func _marker(bone: String) -> Node3D:
	var marker := BoneAttachment3D.new()
	marker.bone_name = bone
	_skeleton().add_child(marker)
	return marker


func _skeleton() -> Skeleton3D:
	return body.find_child("Skeleton3D", true, false)


func _pose(bone: String) -> Quaternion:
	return _skeleton().get_bone_pose_rotation(_skeleton().find_bone(bone))


func _poses(bone: String) -> Array[Quaternion]:
	var poses: Array[Quaternion] = []
	for i in 20:
		await wait_process_frames(1)
		poses.append(_pose(bone))
	return poses


func _most_change(from: Quaternion, poses: Array[Quaternion]) -> float:
	var most := 0.0
	for pose in poses:
		most = maxf(most, pose.angle_to(from))
	return most


func test_a_struck_body_lights_up_for_an_instant() -> void:
	body.flash()
	assert_eq(_brightness(), 1.0)
	await wait_seconds(CharacterModel.FLASH_SECONDS + 0.1)
	assert_eq(_brightness(), 0.0)


func _brightness() -> float:
	var mesh: MeshInstance3D = body.find_children("*", "MeshInstance3D", true, false)[0]
	return mesh.get_instance_shader_parameter("flash")
