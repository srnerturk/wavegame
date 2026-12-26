extends GutTest
## Bodies that share one spot are thrown out of the room by the physics, and an enemy out there
## keeps the door shut for good.

const PACKS := 60

var spawner: EnemySpawner
var prey: Node3D
var _spawned: Array[Enemy] = []


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)
	spawner = EnemySpawner.new()
	spawner.prey = prey
	spawner.process_mode = Node.PROCESS_MODE_DISABLED
	spawner.spawned.connect(func(enemy: Enemy, _kind: StringName) -> void: _spawned.append(enemy))
	add_child_autofree(spawner)
	_spawned.clear()


func _spawn_pack() -> Array[Vector2]:
	_spawned.clear()
	var pack: Array[StringName] = []
	pack.resize(EnemyCatalog.find(EnemyCatalog.SWARMLING).pack_size)
	pack.fill(EnemyCatalog.SWARMLING)
	spawner.spawn(pack)
	var places: Array[Vector2] = []
	for enemy in _spawned:
		places.append(Ground.to_plane(enemy.position))
		enemy.free()
	return places


func test_nobody_in_a_pack_stands_on_another() -> void:
	seed(7)
	var nearest := INF
	for i in PACKS:
		var places := _spawn_pack()
		for a in places.size():
			assert_true(Rect2(-9.2, -6.2, 18.4, 12.4).grow(0.01).has_point(places[a]))
			for b in a:
				nearest = minf(nearest, places[a].distance_to(places[b]))
	assert_gt(nearest, 0.56, "two bodies wide")


## In the middle of the room there is always a place far enough. Here there is none.
func test_even_without_a_safe_place_they_do_not_share_one() -> void:
	seed(7)
	spawner.safe_distance = 100.0
	var places := {}
	for i in 20:
		_spawned.clear()
		spawner.spawn([EnemyCatalog.RUNNER])
		places[_spawned[0].position] = true
	assert_eq(places.size(), 20)


## Two packs may be sent to the same corner of the room.
func test_two_packs_never_stand_in_each_other() -> void:
	var pack: Array[StringName] = []
	pack.resize(EnemyCatalog.find(EnemyCatalog.SWARMLING).pack_size)
	pack.fill(EnemyCatalog.SWARMLING)
	seed(7)
	spawner.spawn(pack)
	seed(7)
	spawner.spawn(pack)
	var nearest := INF
	for a in _spawned.size():
		for b in a:
			nearest = minf(nearest, _spawned[a].position.distance_to(_spawned[b].position))
	assert_gt(nearest, 0.2)


func test_enemies_of_a_harder_level_are_faster() -> void:
	spawner.spawn([EnemyCatalog.RUNNER])
	spawner.pace = 1.2
	spawner.spawn([EnemyCatalog.RUNNER])
	assert_almost_eq(_spawned[1].speed, _spawned[0].speed * 1.2, 0.001)


func test_no_two_of_a_crowd_look_alike_but_all_are_hit_alike() -> void:
	seed(3)
	var crowd: Array[StringName] = []
	crowd.resize(8)
	crowd.fill(EnemyCatalog.RUNNER)
	spawner.spawn(crowd)
	var sizes := {}
	var skins := {}
	var steels := {}
	var body_radius := _spawned[0].body_radius
	for enemy in _spawned:
		var mesh: MeshInstance3D = enemy.get_node("Body").find_children("*", "MeshInstance3D", true, false)[0]
		sizes[enemy._size] = true
		skins[mesh.get_instance_shader_parameter("skin_tone")] = true
		steels[mesh.get_instance_shader_parameter("steel_tone")] = true
		assert_between(enemy._size, 1.0 - Enemy.SIZE_SPREAD, 1.0 + Enemy.SIZE_SPREAD)
		assert_eq(enemy.body_radius, body_radius)
		assert_eq(enemy.scale, Vector3.ONE)
	assert_eq([sizes.size(), skins.size(), steels.size()], [8, 8, 8])


func test_an_elite_and_a_boss_keep_their_size() -> void:
	seed(3)
	spawner.spawn([EnemyCatalog.ELITE_RUNNER, EnemyCatalog.EMBER_GOLEM])
	assert_eq(_spawned[0]._size, Enemy.ELITE_SIZE)
	assert_eq(_spawned[1]._size, 1.0)


func test_in_a_lesson_they_come_out_of_its_entries_one_after_another() -> void:
	spawner.entries = [Vector3(5, 0, 1), Vector3(-5, 0, 1)]
	var places := _come_out([EnemyCatalog.ARCHER, EnemyCatalog.SWARMLING, EnemyCatalog.RUNNER, EnemyCatalog.RUNNER])
	assert_eq(places.slice(0, 2), [Vector2(5, 1), Vector2(-5, 1)] as Array[Vector2])
	for i in 2:
		assert_almost_eq(places[i].distance_to(places[i + 2]), EnemySpawner.PACK_RADIUS, 0.01, "nobody stands on another")


func test_in_a_lesson_nobody_comes_out_on_top_of_the_knight() -> void:
	prey.position = Vector3(5, 0, 2)
	spawner.entries = [Vector3(5, 0, 1), Vector3(-5, 0, 1), Vector3(0, 0, 1)]
	assert_eq(_come_out([EnemyCatalog.RUNNER, EnemyCatalog.SWARMLING]),
		[Vector2(-5, 1), Vector2(0, 1)] as Array[Vector2])


func test_an_archer_keeps_its_place_whoever_is_near() -> void:
	prey.position = Vector3(5, 0, 2)
	spawner.entries = [Vector3(5, 0, 1), Vector3(-5, 0, 1)]
	assert_eq(_come_out([EnemyCatalog.ARCHER, EnemyCatalog.ARCHER]),
		[Vector2(5, 1), Vector2(-5, 1)] as Array[Vector2])


func test_when_the_knight_is_close_to_every_entry_the_farthest_one_is_taken() -> void:
	prey.position = Vector3(1, 0, 0)
	spawner.entries = [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 0)]
	assert_eq(_come_out([EnemyCatalog.RUNNER]), [Vector2(-1, 0)] as Array[Vector2])


func _come_out(kinds: Array[StringName]) -> Array[Vector2]:
	spawner.spawn(kinds)
	var places: Array[Vector2] = []
	places.assign(_spawned.map(func(enemy: Enemy) -> Vector2: return Ground.to_plane(enemy.position)))
	return places


## Two that have run onto one spot can still be thrown thousands of metres by the physics.
func test_whoever_has_been_thrown_out_of_the_room_comes_back() -> void:
	spawner.process_mode = Node.PROCESS_MODE_INHERIT
	spawner.spawn_at(EnemyCatalog.STONE_WHELP, Vector3.ZERO)
	spawner.spawn_at(EnemyCatalog.STONE_WHELP, Vector3(11.0, 0.0, 0.0))
	for enemy in _spawned:
		enemy.set_physics_process(false)
	_spawned[0].global_position = Vector3(2153.0, 0.0, 4262.0)
	await wait_physics_frames(2)
	assert_almost_eq(Ground.to_plane(_spawned[0].global_position), Vector2(9.2, 6.2), Vector2.ONE * 0.1)
	assert_almost_eq(_spawned[1].global_position.x, 11.0, 0.1, "whoever is only near the wall is left alone")
	for enemy in _spawned:
		enemy.free()
