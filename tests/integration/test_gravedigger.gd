extends GutTest
## The gravedigger: heavy, slow, and he always warns for a second or longer. He does not die, he gives up.

const Scene := preload("res://game/enemies/boss/gravedigger.tscn")
const LEAST_WARNING := 1.0

var prey: Node3D
var digger: Gravedigger


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func after_each() -> void:
	Engine.time_scale = 1.0


func _enter(distance: float, attack_name := "") -> void:
	digger = Scene.instantiate()
	digger.prey = prey
	prey.position = Vector3(distance, 0.0, 0.0)
	for attack in digger.find_children("*", "BossAttack", false, false):
		if attack.name != attack_name:
			digger.remove_child(attack)
			attack.free()
	add_child_autofree(digger)
	watch_signals(digger)
	digger._emerging_seconds = Enemy.EMERGE_SECONDS
	digger._roar_seconds = 0.0
	digger._body.scale = Vector3.ONE


func _frames_until(signal_name: String, count := 1) -> int:
	var began := Engine.get_physics_frames()
	await wait_until(func() -> bool: return get_signal_emit_count(digger, signal_name) >= count, 6.0)
	assert_signal_emitted(digger, signal_name)
	return Engine.get_physics_frames() - began


func test_he_warns_long_before_every_blow(attack: String = use_parameters(["Slam", "Sweep"])) -> void:
	_enter(2.0, attack)
	await _frames_until("blow_prepared")
	assert_gte(await _frames_until("struck_prey"), int(LEAST_WARNING * 60.0) - 2)
	assert_signal_emitted(digger, "blow_fell")


func test_the_way_back_of_the_shovel_is_announced_as_long() -> void:
	_enter(2.0, "Sweep")
	await _frames_until("blow_fell")
	assert_gte(await _frames_until("blow_fell", 2), int(LEAST_WARNING * 60.0) - 2)


func test_whoever_walks_away_is_not_struck(attack: String = use_parameters(["Slam", "Sweep"])) -> void:
	_enter(2.0, attack)
	await _frames_until("blow_prepared")
	prey.position = Vector3(-6.0, 0.0, 0.0)
	await _frames_until("blow_fell")
	assert_signal_not_emitted(digger, "struck_prey")


func test_a_circle_on_the_floor_shows_where_the_shovel_comes_down() -> void:
	_enter(2.0, "Slam")
	await _frames_until("blow_prepared")
	assert_true((digger.get_node("Slam/Warning") as DangerMark).visible)
	await _frames_until("ground_shaken")
	assert_false((digger.get_node("Slam/Warning") as DangerMark).visible)


func test_the_sweep_makes_him_redden() -> void:
	_enter(2.0, "Sweep")
	await _frames_until("blow_prepared")
	await wait_seconds(0.8)
	assert_gt(digger._body.menace, 0.5)


func test_he_gives_up_and_stays() -> void:
	_enter(2.0, "Slam")
	await _frames_until("blow_prepared")
	var stage := BossStage.new()
	stage.camera_shake = CameraShake.new()
	stage.time = TimeControl.new()
	var camera := Camera3D.new()
	camera.add_child(stage.camera_shake)
	for part: Node in [camera, stage.time, stage]:
		add_child_autofree(part)
	watch_signals(stage)
	stage.fall(digger)
	assert_false((digger.get_node("Slam/Warning") as DangerMark).visible)
	assert_true(await wait_for_signal(stage.over, 5.0))
	assert_signal_not_emitted(stage, "burst")
	await wait_seconds(0.5)
	assert_true(is_instance_valid(digger))
	assert_true(digger._body.is_inside_tree())
	assert_signal_not_emitted(digger, "struck_prey")


func test_the_circle_covers_the_place_where_the_blade_comes_down() -> void:
	_enter(2.6, "Slam")
	await _frames_until("ground_shaken")
	await wait_process_frames(2)
	var skeleton: Skeleton3D = digger._body._skeleton
	var blade := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("blade"))
	var center := Ground.to_plane((digger.get_node("Slam/Warning") as Node3D).global_position)
	assert_lt(blade.origin.y, 0.6, "it is on the floor")
	assert_lt(Ground.to_plane(blade.origin).distance_to(center), SlamAttack.RADIUS / 2.0)


## The iron tears a red ribbon out of the air, as long as it is on its way to the prey.
func test_the_shovel_leaves_a_trail(attack: String = use_parameters(["Slam", "Sweep"])) -> void:
	_enter(2.0, attack)
	var trail: BladeTrail = digger.find_children("*", "BladeTrail", true, false)[0]
	var widest := 0.0
	while get_signal_emit_count(digger, "blow_fell") == 0:
		await wait_process_frames(1)
		widest = maxf(widest, trail.mesh.get_aabb().size.length())
	assert_gt(widest, 1.0)
	assert_eq(trail.material_override.get_shader_parameter("edge_color"), BeamEffect.HOSTILE_RIM)


func test_he_sits_down_and_goes_on_grumbling() -> void:
	_enter(2.0)
	digger.fall()
	var standing := _head_height()
	await wait_seconds(BossStage.GIVING_UP_SECONDS + 0.5)
	assert_lt(_head_height(), standing - 0.5)


func _head_height() -> float:
	var skeleton: Skeleton3D = digger._body._skeleton
	return (skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone("head"))).origin.y
