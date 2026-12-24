extends GutTest
## The chest stands where it can be reached, opens for who waits beside it, and pays out.

const PLAYER_LAYER := 2

var _body: CharacterBody3D


func after_each() -> void:
	Run._sword = null
	Engine.time_scale = 1.0


func _add_room(layout: StringName) -> Room:
	var room: Room = Run.LAYOUTS[layout].instantiate()
	add_child_autofree(room)
	return room


func _add_body(place: Vector3) -> void:
	_body = CharacterBody3D.new()
	_body.collision_layer = PLAYER_LAYER
	_body.collision_mask = 0
	var shape := CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.position.y = 1.0
	_body.add_child(shape)
	_body.position = place
	add_child_autofree(_body)


func _has_space(room: Room, place: Vector3, radius: float) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = 0.5
	query.shape = shape
	query.transform.origin = place + Vector3.UP * 0.8
	query.collision_mask = Room.WALL_LAYER
	return room.get_world_3d().direct_space_state.intersect_shape(query).is_empty()


func test_there_is_room_to_stand_around_it(layout: StringName = use_parameters(Run.LAYOUTS.keys())) -> void:
	var room := _add_room(layout)
	await wait_physics_frames(2)
	assert_true(_has_space(room, room.chest_place(), CursedChest.REACH), layout)


func test_it_opens_only_for_who_waits_beside_it() -> void:
	var room := _add_room(&"open_hall")
	watch_signals(room)
	room.offer_chest()
	await wait_seconds(CursedChest.HOLD_SECONDS + 0.3)
	assert_signal_not_emitted(room, "chest_opened", "nobody is there")
	_add_body(room.chest_place() + Vector3(1.3, 0, 0))
	await wait_seconds(CursedChest.HOLD_SECONDS * 0.5)
	assert_signal_not_emitted(room, "chest_opened", "passing by is not enough")
	_body.position.x += 6.0
	await wait_seconds(CursedChest.HOLD_SECONDS)
	assert_signal_not_emitted(room, "chest_opened", "it forgets who walked away")
	_body.position.x -= 6.0
	await wait_seconds(CursedChest.HOLD_SECONDS + 0.3)
	assert_signal_emit_count(room, "chest_opened", 1)
	await wait_seconds(CursedChest.HOLD_SECONDS + 0.3)
	assert_signal_emit_count(room, "chest_opened", 1, "only once")


func _start_run() -> Run:
	Run._sword = Run.SWORDS[0]
	var run: Run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	return run


func test_the_run_shows_the_chest_only_when_the_rules_offer_it(
	params: Array = use_parameters([[3, 0], [4, 1]])
) -> void:
	var run := _start_run()
	run._session._room.number = params[0]
	run._session._state = RunSession.State.DOOR_OPEN
	run._open_doors_if_cleared()
	assert_eq(run._room.find_children("*", "CursedChest", true, false).size(), params[1])


func test_opening_it_gives_the_item_and_shows_it() -> void:
	var run := _start_run()
	run._session._room.number = 4
	run._session._state = RunSession.State.DOOR_OPEN
	run._open_doors_if_cleared()
	run._room.chest_opened.emit()
	assert_eq(run._session.inventory.items.size(), 1)
	assert_eq(run._hud.get_node("Unlocks").get_child_count(), 1)


func test_a_blast_with_an_element_freezes_or_burns_what_is_seen(
	params: Array = use_parameters([["froze", "FrostShell"], ["caught_fire", "BurningFlames"]])
) -> void:
	var run := _start_run()
	run._spawner.spawn([EnemyCatalog.RUNNER])
	var id: int = run._enemies.keys()[0]
	var report := StrikeReport.new()
	report.set(params[0], [id] as Array[int])
	run._show_hits(report, 0)
	assert_eq(run._enemies[id].find_children("*", params[1], true, false).size(), 1)
