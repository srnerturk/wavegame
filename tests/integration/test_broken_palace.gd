extends GutTest
## The trial court of the broken palace: whoever is thrown where its balustrade is gone falls into the clouds.

## In the middle of a gap, and in front of a piece that still stands.
const BEFORE_GAP := Vector2(-5.0, 6.6)
const BEFORE_RAIL := Vector2(0.0, 6.6)
const SOUTH := Vector2.DOWN

var run: Run


func after_each() -> void:
	Run._sword = null
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _start() -> void:
	Run._sword = Run.SWORDS[0]
	Run._chapter = ChapterCatalog.BROKEN_PALACE
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	# The first room may be another one.
	run._session._room.layout = &"marble_court"
	run._enter_room()
	run._player.set_active(false)
	await wait_physics_frames(2)


func _enemy_at(place: Vector2, kind := EnemyCatalog.HOLLOW_ARMOUR) -> Enemy:
	var enemy: Enemy = EnemySpawner.SCENES[kind].instantiate()
	enemy.prey = run._player
	enemy.relief = run._room.relief
	enemy.position = Ground.to_world(place)
	run.add_child(enemy)
	run._on_enemy_spawned(enemy, kind)
	enemy._emerging_seconds = Enemy.EMERGE_SECONDS
	return enemy


func _is_known(enemy: Enemy) -> bool:
	return run._enemies.values().has(enemy)


func _falling() -> Array[Node]:
	return run.find_children("*", "FallEffect", true, false)


func test_the_court_belongs_to_the_last_chapter() -> void:
	await _start()
	assert_has(run._session.chapter.layouts, &"marble_court")
	assert_true(ChapterCatalog.is_last(run._session.chapter))
	assert_eq(run._session.chapter.crowd, EnemyCatalog.HOLLOW_ARMOUR)


func test_whoever_is_thrown_through_a_gap_falls_and_pays() -> void:
	await _start()
	var enemy := _enemy_at(BEFORE_GAP)
	var gold := run._session.wallet.balance
	enemy.throw_back(SOUTH)
	assert_true(await wait_until(func() -> bool: return not _falling().is_empty(), 1.0))
	assert_gt(run._session.wallet.balance, gold)
	assert_false(is_instance_valid(enemy) and _is_known(enemy))
	var body: Node3D = _falling()[0]
	await wait_seconds(0.7)
	assert_lt(body.global_position.y, -1.0, "it sinks below the floor")
	assert_gt(body.global_position.z, run._room.size.y / 2.0, "outside of the court")
	assert_true(await wait_until(func() -> bool: return _falling().is_empty(), FallEffect.SECONDS + 1.0))


func test_a_balustrade_still_stops_whoever_is_thrown() -> void:
	await _start()
	var enemy := _enemy_at(BEFORE_RAIL, EnemyCatalog.SHIELDBEARER)
	watch_signals(enemy)
	enemy.throw_back(SOUTH)
	assert_true(await wait_until(func() -> bool: return not enemy.is_thrown, 1.0))
	assert_signal_emitted(enemy, "crashed")
	assert_signal_not_emitted(enemy, "went_over")


func test_nobody_walks_or_is_pushed_over_the_edge() -> void:
	await _start()
	var enemy := _enemy_at(BEFORE_GAP + SOUTH * 0.6)
	enemy.set_physics_process(false)
	for i in 6:
		enemy.knock_back(SOUTH)
	assert_lt(enemy.global_position.z, run._room.size.y / 2.0)
	run._player.global_position = Ground.to_world(BEFORE_GAP)
	for i in 30:
		run._player.move_and_collide(Ground.to_world(SOUTH * 0.2))
	assert_lt(run._player.global_position.z, run._room.size.y / 2.0)


func test_a_heavy_enemy_hangs_on_the_edge_and_climbs_back() -> void:
	await _start()
	var enemy := _enemy_at(BEFORE_GAP, EnemyCatalog.SHIELDBEARER)
	enemy.throw_back(SOUTH)
	assert_true(await wait_until(func() -> bool: return enemy.is_clinging, 1.0))
	var body: Node3D = enemy.get_node("Body")
	await wait_physics_frames(20)
	assert_true(_is_known(enemy))
	assert_lt(body.position.y, -0.5)
	assert_gt(body.position.z, 0.2, "over the edge")
	assert_false(enemy.is_about_to_strike(9.0))
	assert_true(await wait_until(func() -> bool: return not enemy.is_clinging, ArenaSession.CLINGING_SECONDS + 0.5))
	assert_almost_eq(body.position.length(), 0.0, 0.01)


func test_thrown_once_more_the_heavy_one_falls_too() -> void:
	await _start()
	var enemy := _enemy_at(BEFORE_GAP, EnemyCatalog.SHIELDBEARER)
	enemy.throw_back(SOUTH)
	await wait_until(func() -> bool: return enemy.is_clinging, 1.0)
	enemy.throw_back(SOUTH)
	assert_false(enemy.is_clinging)
	assert_true(await wait_until(func() -> bool: return not _falling().is_empty(), 1.0))


func test_the_balustrade_is_whole_and_broken_where_the_rules_say() -> void:
	var room: Room = Run.LAYOUTS[&"marble_court"].instantiate()
	add_child_autofree(room)
	var broken := 0.0
	for parapet: Parapet in room.find_children("*", "Parapet", true, false):
		broken += parapet.pieces.count("~") * Parapet.PIECE
		for body: StaticBody3D in parapet.find_children("*", "StaticBody3D", true, false):
			assert_true(body.collision_layer in [Room.WALL_LAYER, Room.BROKEN_LAYER])
	assert_between(broken, 8.0, 16.0, "enough to aim for, and not the whole side")


## As if the knight stood right behind it and struck towards the gap.
func _strike(enemy: Enemy, damage: int) -> void:
	run._player.global_position = enemy.global_position - Ground.to_world(SOUTH * 1.5)
	var id := enemy.get_instance_id()
	var blow := Swing.single(LineBeam.new(4.0, 1.0, damage), Ground.to_plane(run._player.global_position), SOUTH)
	var target := ArenaSession.Target.new(id, Ground.to_plane(enemy.global_position), 0.4, SOUTH)
	run._show_hits(run._session.strike(blow, [target]), 0)


func test_an_ordinary_blow_close_to_the_gap_is_enough() -> void:
	await _start()
	var enemy := _enemy_at(BEFORE_GAP)
	_strike(enemy, 1)
	assert_true(await wait_until(func() -> bool: return not _falling().is_empty(), 1.0))


func test_whoever_dies_close_to_the_gap_falls_as_well() -> void:
	await _start()
	_strike(_enemy_at(BEFORE_GAP), 500)
	assert_eq(_falling().size(), 1)
	assert_eq(run.find_children("*", "RemainsEffect", true, false).size(), 0)
	var body: Node3D = _falling()[0]
	await wait_seconds(0.6)
	assert_gt(body.global_position.z, run._room.size.y / 2.0)


func test_before_a_whole_balustrade_a_blow_only_pushes() -> void:
	await _start()
	var enemy := _enemy_at(BEFORE_RAIL)
	_strike(enemy, 1)
	assert_false(enemy.is_thrown)


func test_the_first_enemies_bring_the_hint_with_them() -> void:
	await _start()
	_enemy_at(BEFORE_RAIL)
	assert_true(run._explained.has("EDGE_IS_BROKEN"))


func test_a_ram_that_runs_over_the_edge_by_itself_holds_on_to_nothing() -> void:
	await _start()
	var ram: RamBearer = _enemy_at(BEFORE_GAP, EnemyCatalog.RAM_BEARER)
	ram.facing = SOUTH
	ram._enter(RamBearer.State.RUNNING)
	assert_true(await wait_until(func() -> bool: return not _falling().is_empty(), 2.5))


## Bodies that overlap push each other apart, and once pushed whoever stood at the wall right through it: the door
## of that room stayed shut for good.
func test_nobody_is_pushed_through_a_wall_by_the_crowd_around_him(push: float = use_parameters([0.5, 0.9])) -> void:
	await _start()
	var wall := run._room.size.x / 2.0
	var through := 0
	for n in 30:
		var crowd: Array[Enemy] = []
		for i in 4:
			var beside := Ground.to_world(Vector2.from_angle(TAU * i / 3.0 + 0.3) * 0.7) if i else Vector3.ZERO
			var enemy: Enemy = EnemySpawner.SCENES[EnemyCatalog.HOLLOW_ARMOUR if i else EnemyCatalog.RAM_BEARER].instantiate()
			enemy.prey = run._player
			enemy.relief = run._room.relief
			enemy.position = Vector3(-wall + 0.4, 0.0, -5.0) + beside
			run.add_child(enemy)
			enemy.set_physics_process(false)
			crowd.append(enemy)
		if n == 0:
			await wait_physics_frames(1)
		crowd[0].knock_back(Vector2.from_angle(TAU * n / 30.0), push)
		through += int(crowd[0].global_position.x < -wall)
		for enemy in crowd:
			enemy.free()
	assert_eq(through, 0)
