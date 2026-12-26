extends GutTest
## The outer strips of the throne terrace: they tremble first, then they fall, and the floor ends sooner.

const SOUTH := Vector2.DOWN
const WARNING := LooseLedge.WARNING_SECONDS

var room: Room


func before_each() -> void:
	room = Run.LAYOUTS[&"throne_terrace"].instantiate()
	add_child_autofree(room)
	await wait_physics_frames(3)


func _ledge(outward: Vector2) -> LooseLedge:
	for ledge in room.loose_ledges():
		if ledge.outward.is_equal_approx(outward):
			return ledge
	return null


func _break(outward: Vector2) -> void:
	var ledge := _ledge(outward)
	ledge.break_off()
	await wait_for_signal(ledge.broke_away, WARNING + 1.0)
	await wait_physics_frames(3)


func _add_knight(place: Vector2) -> Player:
	var player: Player = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(player)
	player.set_active(false)
	player.place_at(Ground.to_world(place))
	return player


func _add_enemy(place: Vector2, kind := EnemyCatalog.HOLLOW_ARMOUR) -> Enemy:
	var prey := Node3D.new()
	prey.position = Ground.to_world(place + Vector2(0.1, 0.0))
	add_child_autofree(prey)
	var enemy: Enemy = EnemySpawner.SCENES[kind].instantiate()
	enemy.prey = prey
	enemy.speed = 0.01
	enemy.position = Ground.to_world(place)
	add_child_autofree(enemy)
	enemy._emerging_seconds = Enemy.EMERGE_SECONDS
	return enemy


func _is_floor(place: Vector2) -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		Ground.to_world(place, 1.0), Ground.to_world(place, -1.0), Room.FLOOR_LAYER)
	return not room.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _walks_to(place: Vector2) -> Vector2:
	var map := room.get_world_3d().navigation_map
	NavigationServer3D.map_force_update(map)
	var path := NavigationServer3D.map_get_path(map, room.entrance(), Ground.to_world(place), true)
	return Ground.to_plane(path[-1])


func test_the_terrace_has_a_few_of_them_on_different_sides() -> void:
	var sides := {}
	for ledge in room.loose_ledges():
		sides[ledge.outward.round()] = true
	assert_between(room.loose_ledges().size(), 2, 3)
	assert_eq(sides.size(), room.loose_ledges().size())


func test_it_carries_everybody_until_it_breaks() -> void:
	assert_true(_is_floor(Vector2(0, 10)))
	assert_almost_eq(_walks_to(Vector2(0, 10)), Vector2(0, 10), Vector2.ONE * 0.3)
	assert_eq(room.broken_edges.way_over(Vector2(5, 7), SOUTH, true), Vector2.ZERO, "the floor goes on")
	assert_eq(room.broken_edges.way_over(Vector2(5, 11), SOUTH, false), SOUTH)


func test_it_trembles_and_reddens_first_and_falls_after_the_warning() -> void:
	var ledge := _ledge(SOUTH)
	watch_signals(ledge)
	ledge.break_off()
	await wait_seconds(0.4)
	var early := ledge.heat
	assert_gt(early, 0.0)
	assert_ne(ledge.get_node("Part").position, Vector3.ZERO)
	await wait_seconds(0.8)
	assert_gt(ledge.heat, early)
	assert_true(_is_floor(Vector2(0, 10)))
	assert_signal_not_emitted(ledge, "broke_away")
	assert_true(await wait_for_signal(ledge.broke_away, 0.6))
	await wait_physics_frames(3)
	assert_false(_is_floor(Vector2(0, 10)))
	await wait_seconds(0.5)
	assert_lt(ledge.get_node("Part").position.y, -1.0)


func test_afterwards_the_floor_ends_there_at_a_broken_edge() -> void:
	await _break(SOUTH)
	assert_eq(room.broken_edges.way_over(Vector2(5, 7), SOUTH, false), SOUTH)
	assert_eq(room.broken_edges.way_over(Vector2(5, 11), SOUTH, false), Vector2.ZERO)
	assert_eq(room.loose_ledges().size(), 2, "it cannot fall twice")
	assert_lt(_walks_to(Vector2(0, 10)).y, 8.0)
	var knight := _add_knight(Vector2(0, 7))
	for i in 20:
		knight.move_and_collide(Ground.to_world(SOUTH * 0.2))
	assert_lt(knight.global_position.z, 8.0)


func test_every_place_that_is_left_can_be_reached_after_each_one() -> void:
	for ledge in room.loose_ledges():
		await _break(ledge.outward)
		for place: Vector2 in [Vector2(-11, -7), Vector2(11, -7), Vector2(11, 7), Vector2(-11, 7), Vector2(0, -7)]:
			assert_almost_eq(_walks_to(place), place, Vector2.ONE * 0.3)
		for left in room.loose_ledges():
			var middle := left.outward * (room.size / 2.0 + Vector2.ONE * 2.0)
			assert_almost_eq(_walks_to(middle), middle, Vector2.ONE * 0.3)
	assert_eq(room.loose_ledges(), [] as Array[LooseLedge])


func test_the_knight_is_brought_back_and_not_hurt() -> void:
	var knight := _add_knight(Vector2(3, 10.5))
	watch_signals(room)
	await _break(SOUTH)
	assert_lt(knight.global_position.z, 8.0 - Player.BODY_RADIUS)
	assert_almost_eq(knight.global_position.x, 3.0, 0.3)
	assert_almost_eq(knight.global_position.y, 0.0, 0.05)
	assert_signal_not_emitted(room, "player_struck")


## A leap or a dash may still end there a moment later.
func test_who_lands_there_later_is_brought_back_too() -> void:
	await _break(SOUTH)
	var knight := _add_knight(Vector2(3, 10.5))
	await wait_physics_frames(5)
	assert_lt(knight.global_position.z, 8.0 - Player.BODY_RADIUS)


func test_enemies_on_it_go_over_and_the_others_stay() -> void:
	var lost := _add_enemy(Vector2(-3, 10))
	var safe := _add_enemy(Vector2(3, 5))
	watch_signals(lost)
	watch_signals(safe)
	await _break(SOUTH)
	assert_signal_emit_count(lost, "went_over", 1)
	assert_almost_eq(lost.edge, SOUTH, Vector2.ONE * 0.01)
	assert_signal_not_emitted(safe, "went_over")


func test_a_heavy_one_clings_to_the_new_edge_and_climbs_onto_the_floor() -> void:
	var heavy := _add_enemy(Vector2(-3, 10), EnemyCatalog.SHIELDBEARER)
	heavy.went_over.connect(func(outward: Vector2) -> void: heavy.cling(outward, 0.4))
	watch_signals(heavy)
	await _break(SOUTH)
	await wait_seconds(0.6)
	assert_signal_emit_count(heavy, "went_over", 1)
	assert_false(heavy.is_clinging)
	assert_lt(heavy.global_position.z, 8.0)


func test_a_boss_is_too_great_to_fall_with_it() -> void:
	var boss := _add_enemy(Vector2(0, 10), EnemyCatalog.EMBER_GOLEM)
	watch_signals(boss)
	await _break(SOUTH)
	assert_signal_not_emitted(boss, "went_over")
	assert_lt(boss.global_position.z, 8.0 - boss.body_radius + 0.05)


func test_asking_twice_breaks_it_once() -> void:
	var ledge := _ledge(SOUTH)
	watch_signals(ledge)
	ledge.break_off()
	await wait_seconds(0.5)
	ledge.break_off()
	assert_true(await wait_for_signal(ledge.broke_away, WARNING - 0.3))
	await wait_seconds(0.3)
	assert_signal_emit_count(ledge, "broke_away", 1)
