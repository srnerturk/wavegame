extends GutTest
## Height is only seen. Paths, collisions and blows stay on the plane the rules are written in.

const HALL := preload("res://game/rooms/rampart_terrace.tscn")
const HEIGHT := 1.6
const YARD := Vector2(0, 1)
const TERRACE := Vector2(0, -5)

var room: Room
var prey: Node3D


func before_each() -> void:
	room = HALL.instantiate()
	add_child_autofree(room)
	prey = Node3D.new()
	add_child_autofree(prey)
	await wait_physics_frames(3)


func after_each() -> void:
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _enter(kind: String, place: Vector2) -> Enemy:
	var enemy: Enemy = load("res://game/enemies/%s.tscn" % kind).instantiate()
	enemy.prey = prey
	enemy.relief = room.relief
	enemy.position = Ground.to_world(place)
	add_child_autofree(enemy)
	return enemy


func _place_of(body: Node3D) -> Vector2:
	return Ground.to_plane(body.global_position)


func test_an_enemy_stands_on_the_terrace_while_its_solid_body_stays_on_the_plane() -> void:
	prey.position = room.relief.on_ground(TERRACE + Vector2(8, 0))
	var enemy := _enter("runner", TERRACE)
	await wait_physics_frames(3)
	assert_almost_eq(enemy.global_position.y, HEIGHT, 0.01)
	var solid: CollisionShape3D = enemy.get_node("Shape")
	assert_almost_eq(solid.global_position.y, solid.shape.height / 2.0, 0.01)


func test_enemies_take_the_stairs(kind: String = use_parameters(["runner", "swarmling", "shieldbearer"])) -> void:
	prey.position = room.relief.on_ground(TERRACE)
	var enemy := _enter(kind, YARD)
	enemy.speed = 12.0
	var heights: Array[float] = []
	var arrived := func() -> bool:
		heights.append(enemy.global_position.y)
		return _place_of(enemy).distance_to(TERRACE) < 2.0
	assert_true(await wait_until(arrived, 6.0), "%s is stuck at %s" % [kind, enemy.global_position])
	assert_true(heights.any(func(height: float) -> bool: return height > 0.3 and height < 1.3), "climbed")
	assert_almost_eq(enemy.global_position.y, HEIGHT, 0.01)


func test_nobody_is_pushed_over_the_edge() -> void:
	prey.position = room.relief.on_ground(TERRACE)
	var enemy := _enter("runner", Vector2(0, -4))
	await wait_physics_frames(2)
	for i in 20:
		enemy.knock_back(Vector2.DOWN)
	assert_lt(_place_of(enemy).y, -3.0)


func test_the_edge_stops_no_light() -> void:
	var walls := PhysicsWallProbe.new(room.get_world_3d())
	assert_null(walls.probe(YARD, Vector2.UP, 8.0))
	assert_not_null(walls.probe(YARD, Vector2.UP, 14.0), "the outer wall")


func test_an_arrow_rises_with_the_ground() -> void:
	var arrow: Arrow = load("res://game/enemies/arrow.tscn").instantiate()
	arrow.prey = prey
	arrow.relief = room.relief
	arrow.direction = Vector2.UP
	arrow.position = Ground.to_world(YARD)
	prey.position = Vector3(12, 0, 8)
	add_child_autofree(arrow)
	assert_almost_eq(arrow.global_position.y, 0.0, 0.01)
	await wait_until(func() -> bool: return arrow.global_position.z < -4.0, 2.0)
	assert_almost_eq(arrow.global_position.y, HEIGHT, 0.01)


func test_an_archer_sees_its_prey_from_above() -> void:
	prey.position = Ground.to_world(YARD)
	var archer: Archer = _enter("archer", TERRACE)
	watch_signals(archer)
	await wait_for_signal(archer.threat_released, 3.0)
	assert_signal_emitted(archer, "threat_released")


func test_the_player_stands_on_the_ground() -> void:
	var camera := Camera3D.new()
	add_child_autofree(camera)
	camera.make_current()
	var player: Player = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(player)
	player.relief = room.relief
	player.place_at(Ground.to_world(TERRACE))
	assert_almost_eq(player.global_position.y, HEIGHT, 0.01)
	player.place_at(Ground.to_world(YARD))
	assert_almost_eq(player.global_position.y, 0.0, 0.01)
	assert_almost_eq(player.get_node("Shape").global_position.y, 0.7, 0.01)


func test_the_door_on_the_terrace_lets_the_player_out() -> void:
	var player: Player = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(player)
	player.set_active(false)
	player.relief = room.relief
	player.place_at(Vector3(0, 0, -9.5))
	watch_signals(room)
	room.open_doors(false)
	await wait_physics_frames(5)
	assert_signal_emitted(room, "left")


func test_the_visible_ground_is_as_high_as_the_relief_says() -> void:
	var corners := PackedVector3Array()
	for mesh: MeshInstance3D in room.get_node("Shell/Floor/Mesh").find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			corners.append_array(mesh.global_transform * (mesh.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX] as PackedVector3Array))
	assert_gt(corners.size(), 100)
	var highest_step := 0.0
	for corner in corners:
		var height := room.relief.height_at(Ground.to_plane(corner))
		assert_lte(corner.y, height + 0.02, "stone covers the feet at %s" % corner)
		if corner.x > 11.1 and corner.z > -2.9 and corner.z < 0.9:
			highest_step = maxf(highest_step, corner.y)
	assert_between(highest_step, 1.2, HEIGHT)


func test_shaders_get_the_same_heights() -> void:
	var map := ReliefMap.draw(room.relief, room.size)
	var at := func(place: Vector2) -> float:
		return map.get_pixelv(Vector2i((place / room.size + Vector2.ONE / 2.0) * Vector2(map.get_size()))).r
	for place: Vector2 in [YARD, TERRACE, Vector2(13, -1), Vector2(-13, 0)]:
		assert_almost_eq(at.call(place), room.relief.height_at(place), 0.05, str(place))


func test_marks_and_beams_are_fine_enough_to_bend() -> void:
	var mark := DangerMark.new()
	add_child_autofree(mark)
	mark.cover_circle(2.0)
	assert_gt((mark.mesh as PlaneMesh).subdivide_width, 10)
	var beam := ArcBeam.new(4.0, 120.0, 10)
	var distances := {}
	for corner: Vector3 in BeamMesh.build(beam, Vector2.RIGHT, 1.0).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		distances[snappedf(corner.length(), 0.01)] = true
	assert_gt(distances.size(), 6)


## Enemies come from the walls, wherever those are.
func test_the_hall_is_larger_and_so_is_the_place_enemies_come_from() -> void:
	assert_eq(room.size, Vector2(30, 20))
	var spawner := EnemySpawner.new()
	spawner.prey = prey
	spawner.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(spawner)
	spawner.move_into(room)
	var enemies: Array[Enemy] = []
	spawner.spawned.connect(func(enemy: Enemy, _kind: StringName) -> void: enemies.append(enemy))
	for i in 30:
		spawner.spawn([EnemyCatalog.RUNNER])
	for enemy in enemies:
		var place := _place_of(enemy)
		assert_true(is_equal_approx(absf(place.x), 14.2) or is_equal_approx(absf(place.y), 9.2), str(place))
		assert_almost_eq(enemy.global_position.y, room.relief.height_at(place), 0.01)


func test_an_arrow_shot_from_the_terrace_sinks_instead_of_dropping() -> void:
	var arrow: Arrow = load("res://game/enemies/arrow.tscn").instantiate()
	arrow.prey = prey
	arrow.relief = room.relief
	arrow.direction = Vector2.DOWN
	arrow.position = room.relief.on_ground(Vector2(0, -5))
	prey.position = Vector3(12, 0, 8)
	add_child_autofree(arrow)
	var last := [arrow.global_position.y, 0.0]
	await wait_until(func() -> bool:
		last[1] = maxf(last[1], last[0] - arrow.global_position.y)
		last[0] = arrow.global_position.y
		return arrow.global_position.z > 3.0, 2.0)
	assert_lt(last[1], 0.5)
	assert_almost_eq(arrow.global_position.y, 0.0, 0.01)


func test_the_rampart_archer_shoots_into_the_yard_without_leaving_its_post() -> void:
	prey.position = Ground.to_world(Vector2(10, 9))
	var archer := _enter("rampart_archer", Vector2(-10, -8))
	watch_signals(archer)
	await wait_for_signal(archer.threat_released, 3.0)
	assert_signal_emitted(archer, "threat_released")
	assert_almost_eq(_place_of(archer), Vector2(-10, -8), Vector2.ONE * 0.1)


func test_the_rampart_archer_backs_away_but_never_down_the_stairs() -> void:
	var archer := _enter("rampart_archer", Vector2(11, -4))
	prey.position = room.relief.on_ground(Vector2(9, -7))
	await wait_seconds(2.5)
	assert_almost_eq(archer.global_position.y, HEIGHT, 0.01)


func test_whoever_holds_high_ground_comes_out_on_the_terrace() -> void:
	var spawner := EnemySpawner.new()
	spawner.prey = prey
	spawner.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(spawner)
	spawner.move_into(room)
	var enemies: Array[Enemy] = []
	spawner.spawned.connect(func(enemy: Enemy, _kind: StringName) -> void: enemies.append(enemy))
	for i in 20:
		spawner.spawn([EnemyCatalog.RAMPART_ARCHER])
	for enemy in enemies:
		assert_almost_eq(enemy.global_position.y, HEIGHT, 0.01)
		assert_gt(_place_of(enemy).distance_to(_place_of(prey)), spawner.safe_distance - 0.01)
