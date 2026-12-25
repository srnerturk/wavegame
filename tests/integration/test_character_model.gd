extends GutTest
## The body does what the scenes tell it to, whatever model is inside.

const KNIGHT := preload("res://content/models/knight.glb")
const DAWN := preload("res://content/models/swords/dawn.glb")

var body: CharacterModel
var _arm: Node3D


func before_each() -> void:
	_arm = null
	body = CharacterModel.new()
	body.model = KNIGHT
	add_child_autofree(body)
	await wait_process_frames(2)


func after_each() -> void:
	Engine.time_scale = 1.0


func test_runs_when_it_moves_and_rests_when_it_stops() -> void:
	var still := _pose("thigh.L")
	body.move(Vector2.RIGHT)
	await wait_seconds(0.25)
	assert_gt(_most_change(still, await _poses("thigh.L")), 0.3)
	body.move(Vector2.ZERO)
	await wait_seconds(0.4)
	assert_lt(_pose("thigh.L").angle_to(still), 0.15)


func test_an_action_ends_by_itself() -> void:
	body.play(&"dawn_1")
	await wait_process_frames(3)
	assert_true(body.is_playing(&"dawn_1"))
	await wait_seconds(1.2)
	assert_false(body.is_playing(&"dawn_1"))


func test_a_new_action_cuts_off_the_last_one() -> void:
	body.play(&"dawn_1")
	await wait_process_frames(3)
	body.play(&"dash")
	await wait_process_frames(3)
	assert_false(body.is_playing(&"dawn_1"))
	assert_true(body.is_playing(&"dash"))


func test_running_goes_on_under_a_swing() -> void:
	body.move(Vector2.RIGHT)
	await wait_seconds(0.3)
	body.play(&"spear_3")
	await wait_seconds(0.1)
	assert_gt(_most_change(_pose("thigh.L"), await _poses("thigh.L")), 0.3)


func test_a_standing_body_steps_into_its_swing() -> void:
	body.is_fluid = true
	var leg := _pose("thigh.L")
	body.play(&"spear_3")
	await wait_seconds(0.12)
	assert_gt(_pose("thigh.L").angle_to(leg), 0.3)


func test_a_fluid_body_flows_into_its_actions() -> void:
	var stiff := await _largest_jump()
	body.is_fluid = true
	await wait_seconds(1.5)
	assert_lt(await _largest_jump(), stiff * 0.6)


func test_strafing_turns_the_legs_and_not_the_chest() -> void:
	var legs := [_marker("thigh.R"), _marker("thigh.L")]
	var arms := [_marker("upper_arm.R"), _marker("upper_arm.L")]
	body.move(Vector2.DOWN)
	await wait_seconds(0.4)
	var sideways := _side_of(legs[0], legs[1])
	assert_almost_eq(-sideways, sin(Stride.MOST_TURN), 0.2, "legs")
	assert_lt(absf(_side_of(arms[0], arms[1])), 0.35, "chest")


## It would be odd to admire a sword in the middle of a fight.
func test_only_a_long_rest_brings_a_look_at_the_sword() -> void:
	body.is_fluid = true
	body.play(&"dash")
	var hand := _marker("hand.R")
	Engine.time_scale = 6.0
	await wait_seconds(1.5)
	var rest := hand.global_position.y
	await wait_seconds(3.5)
	body.move(Vector2.RIGHT)
	await wait_seconds(0.5)
	body.move(Vector2.ZERO)
	await wait_seconds(2.0)
	assert_lt(hand.global_position.y, rest + 0.08, "it has only just stopped")
	await wait_seconds(5.5)
	assert_gt(hand.global_position.y, rest + 0.12)


func test_a_last_action_stays_in_its_last_pose() -> void:
	var beaten := CharacterModel.new()
	beaten.model = KNIGHT
	beaten.whole_body_actions = [&"defeat"]
	add_child_autofree(beaten)
	var skeleton: Skeleton3D = beaten.find_child("Skeleton3D", true, false)
	var pelvis := skeleton.find_bone("pelvis")
	beaten.play_last(&"defeat")
	Engine.time_scale = 4.0
	await wait_seconds(4.0)
	assert_lt(skeleton.get_bone_pose_position(pelvis).y, 0.45)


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


## The most the sword arm turns within one frame when a blow cuts off another.
func _largest_jump() -> float:
	body.play(&"dawn_1")
	await wait_seconds(0.2)
	var last := _shown_arm()
	var most := 0.0
	body.play(&"dawn_1")
	for i in 8:
		await wait_process_frames(1)
		most = maxf(most, _shown_arm().angle_to(last))
		last = _shown_arm()
	return most


func _shown_arm() -> Quaternion:
	if not _arm:
		_arm = _marker("upper_arm.R")
	return _arm.global_basis.get_rotation_quaternion()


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


## The cape is cloth: it comes after the body and swings out again.
func test_what_hangs_from_a_fluid_body_comes_after_it() -> void:
	var fluid := CharacterModel.new()
	fluid.model = KNIGHT
	fluid.is_fluid = true
	add_child_autofree(fluid)
	await wait_seconds(0.5)
	var skeleton: Skeleton3D = fluid.find_child("Skeleton3D", true, false)
	for bone: String in ["cape3", "plume3"]:
		var end := BoneAttachment3D.new()
		end.bone_name = bone
		skeleton.add_child(end)
		await wait_process_frames(2)
		var before := end.global_position
		for i in 6:
			fluid.position.z += 0.1
			await wait_process_frames(1)
		var behind := before.z + 0.6 - end.global_position.z
		assert_gt(behind, 0.04, bone)
		await wait_seconds(1.2)
		assert_almost_eq(end.global_position.z, before.z + 0.6, 0.05, "%s hangs again" % bone)


func test_the_echo_of_a_body_has_no_chain_of_its_own() -> void:
	body.hold(preload("res://game/swords/light_chain.tscn"))
	await wait_process_frames(2)
	assert_eq(body.copy_pose().find_children("*", "MultiMeshInstance3D", true, false).size(), 0)
