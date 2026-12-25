extends GutTest
## The boss warns before every blow, and everything it does can be escaped.

const GolemScene := preload("res://game/enemies/boss/ember_golem.tscn")
const ENTRANCE := BossStages.CHANGE_SECONDS + 0.1

var prey: Node3D
var golem: EmberGolem


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func after_each() -> void:
	Engine.time_scale = 1.0


func _enter(distance: float, attacks: Array[String] = []) -> void:
	golem = GolemScene.instantiate()
	golem.prey = prey
	prey.position = Vector3(distance, 0, 0)
	for attack in golem.find_children("*", "BossAttack", false, false):
		if not attack.name in attacks:
			golem.remove_child(attack)
			attack.free()
	add_child_autofree(golem)
	watch_signals(golem)


func _wall_at(x: float) -> void:
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(1, 4, 20)
	wall.add_child(shape)
	wall.position = Vector3(x + 0.5, 0, 0)
	add_child_autofree(wall)


func _mark(attack: String) -> DangerMark:
	return golem.get_node(attack + "/Warning")


func _wait_for_mark(attack: String) -> void:
	var frames := 0
	while not _mark(attack).visible and frames < 240:
		await wait_physics_frames(1)
		frames += 1
	assert_true(_mark(attack).visible, attack)


func _seconds_until(signal_name: String) -> float:
	var began := Engine.get_physics_frames()
	while get_signal_emit_count(golem, signal_name) == 0 and _seconds_since(began) < 5.0:
		await wait_physics_frames(1)
	return _seconds_since(began)


func _seconds_since(frame: int) -> float:
	return (Engine.get_physics_frames() - frame) / 60.0


func test_roars_before_it_moves() -> void:
	_enter(8.0)
	await wait_seconds(0.8)
	assert_almost_eq(golem.global_position.x, 0.0, 0.05)
	assert_true((golem.get_node("Body") as CharacterModel).is_playing(&"roar"))
	await wait_seconds(0.8)
	assert_gt(golem.global_position.x, 0.2)


func test_the_fist_crushes_whoever_stays_in_its_circle() -> void:
	_enter(2.0, ["Fist"])
	await _wait_for_mark("Fist")
	assert_almost_eq(_mark("Fist").size.x, FistAttack.RADIUS * 2.0, 0.01)
	var took: float = await _seconds_until("prey_crushed")
	assert_almost_eq(took, FistAttack.WINDUP_SECONDS, 0.1)
	assert_signal_not_emitted(golem, "struck_prey")
	assert_signal_emitted(golem, "ground_shaken")


func test_the_fist_misses_whoever_leaves() -> void:
	_enter(2.0, ["Fist"])
	await _wait_for_mark("Fist")
	prey.position = Vector3(2.0, 0, 4.0)
	await wait_seconds(FistAttack.WINDUP_SECONDS + 0.2)
	assert_signal_emitted(golem, "ground_shaken")
	assert_signal_not_emitted(golem, "prey_crushed")


func test_the_charge_strikes_along_its_lane_and_ends_dazed_at_the_wall() -> void:
	_wall_at(9.0)
	_enter(6.0, ["Charge"])
	await _wait_for_mark("Charge")
	assert_almost_eq(_mark("Charge").size, Vector2(9.0, ChargeAttack.WIDTH), Vector2(0.2, 0.01))
	var took: float = await _seconds_until("struck_prey")
	assert_gt(took, ChargeAttack.WINDUP_SECONDS)
	await _seconds_until("wall_struck")
	var place := golem.global_position.x
	assert_almost_eq(place, 9.0 - golem.body_radius, 0.3)
	assert_true((golem.get_node("Body") as CharacterModel).is_playing(&"stunned"))
	await wait_seconds(ChargeAttack.STUNNED_SECONDS - 0.2)
	assert_almost_eq(golem.global_position.x, place, 0.05)


func test_it_charges_at_prey_that_stays_close_too() -> void:
	_wall_at(9.0)
	_enter(2.0, ["Charge"])
	await _wait_for_mark("Charge")


func test_a_step_aside_escapes_the_charge() -> void:
	_wall_at(9.0)
	_enter(6.0, ["Charge"])
	await _wait_for_mark("Charge")
	prey.position.z = 1.6
	await _seconds_until("wall_struck")
	assert_signal_not_emitted(golem, "struck_prey")


func test_fire_lanes_and_guards_wait_for_the_second_stage() -> void:
	_enter(5.0, ["FireLanes", "Guards"])
	await wait_seconds(3.0)
	assert_signal_not_emitted(golem, "attack_started")
	golem.enter_stage(2)
	await _seconds_until("attack_started")
	assert_signal_emitted(golem, "attack_started")


func test_guards_are_called_by_a_roar() -> void:
	_enter(5.0, ["Guards"])
	golem.enter_stage(2)
	await _seconds_until("guards_called")
	assert_signal_emit_count(golem, "guards_called", 1)
	assert_true((golem.get_node("Body") as CharacterModel).is_playing(&"roar"))


func test_a_new_stage_cuts_the_attack_short() -> void:
	_enter(2.0, ["Fist"])
	await _wait_for_mark("Fist")
	golem.enter_stage(2)
	assert_false(_mark("Fist").visible)
	await wait_seconds(BossStages.CHANGE_SECONDS - 0.1)
	assert_signal_not_emitted(golem, "prey_crushed")


func test_the_fist_is_announced_and_comes_down() -> void:
	_enter(2.0, ["Fist"])
	await _wait_for_mark("Fist")
	assert_signal_emitted_with_parameters(golem, "blow_prepared", [FistAttack.BLOW])
	assert_signal_not_emitted(golem, "blow_fell")
	await _seconds_until("blow_fell")
	assert_signal_emitted_with_parameters(golem, "blow_fell", [FistAttack.BLOW])


func test_both_fists_are_announced_and_come_down() -> void:
	_enter(5.0, ["FireLanes"])
	golem.enter_stage(2)
	await _seconds_until("blow_prepared")
	assert_signal_emitted_with_parameters(golem, "blow_prepared", [FireLanesAttack.BLOW])
	assert_signal_not_emitted(golem, "blow_fell")
	await _seconds_until("blow_fell")
	assert_signal_emitted_with_parameters(golem, "blow_fell", [FireLanesAttack.BLOW])


func test_the_charge_is_announced_before_the_run() -> void:
	_wall_at(9.0)
	_enter(6.0, ["Charge"])
	await _wait_for_mark("Charge")
	assert_signal_emitted_with_parameters(golem, "blow_prepared", [ChargeAttack.BLOW])
	var took: float = await _seconds_until("blow_fell")
	assert_almost_eq(took, ChargeAttack.WINDUP_SECONDS, 0.1)
	assert_signal_not_emitted(golem, "wall_struck")
	assert_signal_emitted_with_parameters(golem, "blow_fell", [ChargeAttack.BLOW])


func test_it_tells_when_its_attack_is_broken_off() -> void:
	_enter(2.0, ["Fist"])
	golem.enter_stage(2)
	assert_signal_not_emitted(golem, "attack_broken_off")
	await _wait_for_mark("Fist")
	golem.fall()
	assert_signal_emit_count(golem, "attack_broken_off", 1)


func test_the_fire_bar_tells_when_it_burns_and_when_it_dies_down() -> void:
	_enter(3.0)
	var bar: GolemFireBar = golem.get_node("FireBar")
	watch_signals(bar)
	golem.enter_stage(3)
	assert_signal_emitted_with_parameters(golem, "fire_bar_lit", [bar])
	assert_signal_not_emitted(bar, "ignited")
	await wait_seconds(GolemFireBar.WARNING_SECONDS + 0.1)
	assert_signal_emitted(bar, "ignited")
	assert_signal_not_emitted(bar, "died_down")
	golem.fall()
	assert_signal_emitted(bar, "died_down")


func test_fire_bars_warn_and_then_turn_in_the_last_stage() -> void:
	_enter(3.0)
	await wait_seconds(ENTRANCE)
	var bar: GolemFireBar = golem.get_node("FireBar")
	assert_false(bar.is_burning)
	golem.enter_stage(3)
	assert_true((bar.get_node("Warning") as DangerMark).visible)
	await wait_seconds(GolemFireBar.WARNING_SECONDS - 0.1)
	assert_signal_not_emitted(golem, "struck_prey")
	await wait_seconds(0.2)
	assert_true(bar.is_burning)
	var before := bar.rotation.y
	await wait_seconds(0.3)
	assert_ne(bar.rotation.y, before)


func test_a_bar_burns_only_where_it_is() -> void:
	_enter(3.0)
	var bar: GolemFireBar = golem.get_node("FireBar")
	assert_true(bar.covers(Vector2(3.0, 0.0)))
	assert_true(bar.covers(Vector2(-3.0, 0.0)), "two arms")
	assert_false(bar.covers(Vector2(3.0, 1.0)))
	assert_false(bar.covers(Vector2(GolemFireBar.REACH + 0.5, 0.0)))


func test_neither_blows_nor_a_black_hole_move_it() -> void:
	_enter(5.0)
	golem.knock_back(Vector2.LEFT)
	golem.pull_towards(Vector2(5, 0), 1.0, 3.0)
	assert_eq(golem.global_position, Vector3.ZERO)


func test_ice_slows_it_only_a_little() -> void:
	_enter(12.0)
	await wait_seconds(ENTRANCE + 0.3)
	var free := Ground.to_plane(golem.velocity).length()
	golem.slow(2.0)
	await wait_physics_frames(3)
	assert_almost_eq(Ground.to_plane(golem.velocity).length(), free * 0.85, 0.02)


func test_a_fallen_golem_is_harmless() -> void:
	_enter(2.0, ["Fist"])
	await _wait_for_mark("Fist")
	golem.fall()
	assert_false(_mark("Fist").visible)
	await wait_seconds(1.0)
	assert_signal_not_emitted(golem, "prey_crushed")


func test_fire_lanes_leave_room_between_them(is_across: bool = use_parameters([false, true])) -> void:
	var lanes: FireLanes = load("res://game/enemies/boss/fire_lanes.tscn").instantiate()
	lanes.prey = prey
	prey.position = Vector3(1.0, 0, 1.0)
	lanes.lay(Ground.to_plane(prey.position), is_across)
	add_child_autofree(lanes)
	watch_signals(lanes)
	assert_true(lanes.covers(Vector2(1.0, 1.0)), "one lies under its prey")
	var step := Vector2(FireLanes.SPACING / 2.0, 0) if not is_across else Vector2(0, FireLanes.SPACING / 2.0)
	assert_false(lanes.covers(Vector2(1.0, 1.0) + step))
	assert_true(lanes.covers(Vector2(1.0, 1.0) + step * 2.0))
	await wait_seconds(0.7)
	assert_signal_not_emitted(lanes, "struck_prey")
	await wait_seconds(0.4)
	assert_signal_emitted(lanes, "struck_prey")
	await wait_seconds(3.0)
	assert_false(is_instance_valid(lanes))
