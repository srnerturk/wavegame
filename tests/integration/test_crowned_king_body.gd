extends GutTest
## The Crowned King: he rides his throne, stands up behind a shield of light, and pulls at the light of the knight.

const Scene := preload("res://game/enemies/boss/crowned_king.tscn")

var prey: Node3D
var king: CrownedKing


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func _enter(place: Vector2, attacks: Array[String]) -> void:
	king = Scene.instantiate()
	king.prey = prey
	prey.position = Ground.to_world(place)
	for attack in king.find_children("*", "BossAttack", false, false):
		if not attack.name in attacks:
			king.remove_child(attack)
			attack.free()
	add_child_autofree(king)
	watch_signals(king)
	king._emerging_seconds = Enemy.EMERGE_SECONDS
	king._roar_seconds = 0.0
	king._body.scale = Vector3.ONE


func _until(signal_name: String, seconds := 6.0) -> bool:
	return await wait_until(func() -> bool: return get_signal_emit_count(king, signal_name) > 0, seconds)


func _parapet(pieces: String) -> void:
	var parapet := Parapet.new()
	parapet.pieces = pieces
	parapet.position = Vector3(6.0, 0.0, 0.0)
	parapet.rotation.y = -PI / 2.0
	add_child_autofree(parapet)


func test_he_sits_on_his_throne_and_moves_with_it() -> void:
	_enter(Vector2(9.0, 0.0), [])
	await wait_physics_frames(4)
	assert_true(king.is_riding)
	var seat: Node3D = king._king
	assert_true(king._throne.is_ancestor_of(seat))
	assert_almost_eq(seat.global_position.y, king.global_position.y, 0.25)
	assert_lt(Ground.to_plane(seat.global_position - king.global_position).length(), 0.4)
	assert_gt(seat.global_basis.x.dot(king._throne.global_basis.x), 0.9, "he looks ahead")
	assert_gt(seat.global_basis.y.y, 0.9, "he sits upright")


func test_the_throne_reddens_and_strikes_with_its_paw() -> void:
	_enter(Vector2(1.6, 0.0), ["Claw"])
	assert_true(await wait_until(func() -> bool: return king._throne.menace > 0.5, 2.0))
	assert_signal_not_emitted(king, "struck_prey")
	assert_true(await _until("struck_prey", 1.0))
	assert_eq(king._throne.menace, 0.0)


func test_the_paw_misses_whoever_stands_behind() -> void:
	_enter(Vector2(1.6, 0.0), ["Claw"])
	await _until("blow_prepared")
	prey.position = Vector3(-2.0, 0.0, 0.0)
	assert_true(await _until("blow_fell"))
	await wait_physics_frames(3)
	assert_signal_not_emitted(king, "struck_prey")


func test_at_a_broken_edge_the_throne_hangs_over_and_he_is_open() -> void:
	_parapet("~~~~")
	_enter(Vector2(5.0, 0.0), ["Charge"])
	await _until("blow_fell")
	prey.position = Vector3(0.0, 0.0, 6.0)
	assert_true(await _until("left_open", 2.0))
	assert_almost_eq(get_signal_parameters(king, "left_open")[0] as float, ThroneCharge.HANGING_SECONDS, 0.01)
	assert_signal_not_emitted(king, "went_over")
	assert_signal_not_emitted(king, "wall_struck")
	var place := king.global_position
	await wait_seconds(ThroneCharge.HANGING_SECONDS - 0.5)
	assert_almost_eq(king.global_position, place, Vector3.ONE * 0.05)


func test_a_wall_stops_the_throne_without_opening_him() -> void:
	_parapet("====")
	_enter(Vector2(5.0, 0.0), ["Charge"])
	await _until("blow_fell")
	prey.position = Vector3(0.0, 0.0, 6.0)
	assert_true(await _until("wall_struck", 2.0))
	assert_signal_not_emitted(king, "left_open")


func test_the_running_throne_strikes_once() -> void:
	_enter(Vector2(5.0, 0.0), ["Charge"])
	assert_true(await _until("struck_prey", 3.0))
	await wait_seconds(0.3)
	assert_signal_emit_count(king, "struck_prey", 1)


func test_he_stands_up_and_leaves_his_throne_behind() -> void:
	_enter(Vector2(9.0, 0.0), [])
	var throne: WeakRef = weakref(king._throne)
	await wait_physics_frames(2)
	king.enter_stage(2)
	assert_signal_emit_count(king, "throne_fell", 1)
	assert_false(king.is_riding)
	assert_eq(king._body, king._king)
	assert_false(king.is_ancestor_of(throne.get_ref()))
	await wait_seconds(CrownedKing.RISING_SECONDS + 0.1)
	assert_almost_eq(king._king.position.length(), 0.0, 0.02)
	assert_almost_eq(king._king.basis.y.y, 1.0, 0.01)
	assert_true(await wait_until(func() -> bool: return throne.get_ref() == null, 6.0))


func test_a_lost_shield_staggers_him() -> void:
	_enter(Vector2(9.0, 0.0), [])
	king.enter_stage(2)
	king.light_shield = LightShield.new()
	await wait_seconds(CrownedKing.RISING_SECONDS + 0.1)
	assert_true(king._halo.visible)
	king.light_shield.shatter()
	assert_true(await _until("left_open", 0.5))
	assert_signal_emitted(king, "shield_broken")
	assert_false(king._halo.visible)


func test_his_slam_shakes_the_terrace() -> void:
	_enter(Vector2(2.6, 0.0), ["Slam"])
	king.enter_stage(2)
	assert_true(await _until("terrace_struck"))
	assert_signal_emitted(king, "ground_shaken")
	assert_signal_emitted(king, "struck_prey")


func test_he_pulls_the_light_out_and_it_burns_him_when_the_knight_keeps_away() -> void:
	_enter(Vector2(8.0, 0.0), ["Drain"])
	king.enter_stage(3)
	assert_true(await _until("light_pulled", 3.0))
	assert_signal_emitted_with_parameters(king, "blow_prepared", [DrainAttack.DRAIN])
	assert_true(await _until("light_flowed_back", DrainAttack.SECONDS + 1.0))
	assert_signal_not_emitted(king, "struck_prey")
	assert_signal_emitted(king, "left_open")


func test_whoever_is_pulled_to_him_is_seized() -> void:
	_enter(Vector2(2.0, 0.0), ["Drain"])
	king.enter_stage(3)
	assert_true(await _until("struck_prey", DrainAttack.SECONDS + 3.0))
	assert_signal_not_emitted(king, "left_open")


func test_he_falls_out_of_the_world_and_his_crown_stays() -> void:
	_enter(Vector2(9.0, 0.0), [])
	var camera := Camera3D.new()
	add_child_autofree(camera)
	camera.look_at_from_position(Vector3(0.0, 12.0, 12.0), Vector3.ZERO)
	camera.make_current()
	king.enter_stage(2)
	await wait_seconds(0.2)
	var end := KingFall.create(king, Vector2(4.0, 0.0))
	watch_signals(end)
	add_child(end)
	await wait_seconds(KingFall.BURST_SECONDS + 0.2)
	assert_signal_emitted(end, "burst")
	assert_eq(find_children("*", "FallEffect", true, false).size() + end.find_children("*", "FallEffect", true, false).size(), 1)
	assert_true(await wait_for_signal(end.over, 5.0))
	assert_signal_emit_count(end, "crown_fell", 1)
	assert_true(end.crown_place().is_finite())
	end.queue_free()
