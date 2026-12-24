extends GutTest
## It leaps where its prey stood, and jumps down from a terrace instead of taking the stairs.

const LAST_MOMENT := CounterBlow.LAST_MOMENT_SECONDS

var prey: Node3D


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func _enter(place: Vector2, relief := Relief.new()) -> SnowWolf:
	var wolf: SnowWolf = load("res://game/enemies/snow_wolf.tscn").instantiate()
	wolf.prey = prey
	wolf.relief = relief
	wolf.position = Ground.to_world(place)
	add_child_autofree(wolf)
	return wolf


func test_its_leap_strikes_who_stays() -> void:
	var wolf := _enter(Vector2(3, 0))
	watch_signals(wolf)
	await wait_for_signal(wolf.struck_prey, 3.0)
	assert_signal_emit_count(wolf, "attack_started", 1)
	assert_signal_emit_count(wolf, "struck_prey", 1)


func test_whoever_steps_aside_is_safe() -> void:
	var wolf := _enter(Vector2(3, 0))
	watch_signals(wolf)
	await wait_for_signal(wolf.attack_started, 3.0)
	var mark: DangerMark = wolf.get_node("Body/Warning")
	assert_true(mark.visible)
	assert_eq(mark.shape, FloorSeal.Shape.LANE)
	prey.position = Vector3(0, 0, 1.6)
	await wait_physics_frames(roundi((SnowWolf.CROUCH_SECONDS + SnowWolf.LEAP_SECONDS) * 60.0) + 3)
	assert_signal_not_emitted(wolf, "struck_prey")
	assert_false(mark.visible)


func test_the_marked_lane_is_as_long_as_the_leap() -> void:
	var wolf := _enter(Vector2(3, 0))
	await wait_for_signal(wolf.attack_started, 3.0)
	var from := Ground.to_plane(wolf.global_position)
	prey.position = Vector3(0, 0, 9)
	await wait_physics_frames(roundi((SnowWolf.CROUCH_SECONDS + SnowWolf.LEAP_SECONDS) * 60.0) + 1)
	assert_almost_eq(Ground.to_plane(wolf.global_position).distance_to(from), SnowWolf.LEAP_LENGTH, 0.5)


func test_its_leap_is_close_only_at_the_end_of_the_crouch() -> void:
	var wolf := _enter(Vector2(3, 0))
	await wait_for_signal(wolf.attack_started, 3.0)
	assert_false(wolf.is_about_to_strike(LAST_MOMENT))
	assert_true(await wait_until(func() -> bool: return wolf.is_about_to_strike(LAST_MOMENT), 1.0))
	prey.position = Vector3(0, 0, 5)
	assert_false(wolf.is_about_to_strike(LAST_MOMENT))


func _terrace() -> Room:
	var room: Room = load("res://game/rooms/rampart_terrace.tscn").instantiate()
	add_child_autofree(room)
	return room


func test_it_jumps_down_from_the_terrace() -> void:
	var room := _terrace()
	await wait_physics_frames(3)
	prey.position = Vector3(1, 0, 4)
	var wolf := _enter(Vector2(1, -7), room.relief)
	var highest_step := [0.0]
	var last := [INF]
	var landed := func() -> bool:
		var height := wolf.get_node("Body").global_position.y as float
		if last[0] != INF:
			highest_step[0] = maxf(highest_step[0], absf(height - last[0]))
		last[0] = height
		return wolf.global_position.z > -2.0
	assert_true(await wait_until(landed, 3.0), "stuck at %s" % wolf.global_position)
	assert_lt(absf(wolf.global_position.x - 1.0), 3.0, "not by the stairs")
	await wait_physics_frames(20)
	assert_almost_eq(wolf.get_node("Body").global_position.y, 0.0, 0.7)
	assert_lt(highest_step[0], 0.5, "it falls, it does not vanish")
	assert_eq(wolf.collision_mask & Room.EDGE_LAYER, Room.EDGE_LAYER)


func test_it_does_not_leap_up_a_wall() -> void:
	var room := _terrace()
	await wait_physics_frames(3)
	prey.position = room.relief.on_ground(Vector2(0, -3.6))
	var wolf := _enter(Vector2(0, -2), room.relief)
	watch_signals(wolf)
	await wait_seconds(1.5)
	assert_signal_not_emitted(wolf, "attack_started")
	assert_gt(Ground.to_plane(wolf.global_position).distance_to(Vector2(0, -2)), 2.0, "it takes the stairs")
