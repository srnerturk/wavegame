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
