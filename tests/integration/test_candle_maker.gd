extends GutTest
## The candle maker waits beside the door of some rooms and tells a little more in every run.

var store: FakeProgressStore
var run: Run


func before_each() -> void:
	store = FakeProgressStore.new()
	Run._sword = Run.SWORDS[0]
	run = load("res://game/run/run.tscn").instantiate()
	run.progress_store = store
	add_child_autofree(run)


func after_each() -> void:
	Run._sword = null
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _makers() -> Array[Node]:
	return run.find_children("*", "CandleMaker", true, false)


func _clear_room() -> void:
	run._session._state = RunSession.State.DOOR_OPEN
	run._open_doors_if_cleared()


func _is_talking(maker: CandleMaker) -> bool:
	return not maker.find_children("*", "Conversation", true, false).is_empty()


func test_he_comes_when_the_first_room_is_won() -> void:
	assert_eq(_makers().size(), 0)
	_clear_room()
	assert_eq(_makers().size(), 1)


func test_he_talks_to_whoever_comes_close_and_the_run_goes_on() -> void:
	_clear_room()
	var maker: CandleMaker = _makers()[0]
	await wait_process_frames(2)
	assert_false(_is_talking(maker))
	run._player.place_at(maker.global_position + Vector3(0.0, 0.0, 1.5))
	await wait_process_frames(2)
	assert_true(_is_talking(maker))
	assert_true(run._player.is_physics_processing())
	run._player.place_at(run._room.entrance() + Vector3(0.0, 0.0, 0.0))
	await wait_process_frames(2)
	assert_false(_is_talking(maker))
	assert_eq(store.progress.seen_scenes.size(), 0, "not heard to the end")


func test_what_was_heard_is_remembered() -> void:
	_clear_room()
	var maker: CandleMaker = _makers()[0]
	run._player.place_at(maker.global_position + Vector3(0.0, 0.0, 1.5))
	await wait_process_frames(2)
	var talk: Conversation = maker.find_children("*", "Conversation", true, false)[0]
	for line in 4:
		talk.advance()
	assert_eq(store.progress.seen_scenes, [&"cathedral_greeting_1"] as Array[StringName])
	assert_gt(store.saves, 0)
	await wait_process_frames(3)
	assert_false(_is_talking(maker), "he says it once")


func test_he_leaves_the_way_free_in_every_room(layout: StringName = use_parameters(Run.LAYOUTS.keys())) -> void:
	var room: Room = Run.LAYOUTS[layout].instantiate()
	room.position = Vector3(200.0, 0.0, 0.0)
	add_child_autofree(room)
	await wait_physics_frames(3)
	var place := room.guest_place()
	var shape := CylinderShape3D.new()
	shape.radius = CandleMaker.RADIUS
	shape.height = 1.0
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform.origin = place + Vector3.UP * 0.8
	query.collision_mask = Room.WALL_LAYER | Room.EDGE_LAYER
	assert_eq(room.get_world_3d().direct_space_state.intersect_shape(query).size(), 0, layout)
	query.transform.origin = place + Vector3.DOWN * 0.5
	query.collision_mask = Room.FLOOR_LAYER
	assert_gt(room.get_world_3d().direct_space_state.intersect_shape(query).size(), 0, "%s has no floor" % layout)
	assert_gt(place.distance_to(room.get_node("Shell/Door").global_position), 2.0, layout)
