extends GutTest
## The rooms of the second chapter: large, all different, and passable to their last corner.

const TRAPS := {LayoutCatalog.HazardKind.SPIKES: "Spikes", LayoutCatalog.HazardKind.ICICLES: "FallingIcicle", LayoutCatalog.HazardKind.ICE: "IceSheet"}
const PLAYER_RADIUS := 0.5

var layouts := ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS).layouts


func after_each() -> void:
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _open(layout: StringName) -> Room:
	var room: Room = Run.LAYOUTS[layout].instantiate()
	add_child_autofree(room)
	await wait_physics_frames(3)
	return room


func test_a_room_holds_the_trap_it_is_known_for(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	assert_eq(room.size, Vector2(30, 20))
	var hazard := LayoutCatalog.HAZARDS[layout]
	if TRAPS.has(hazard):
		assert_gt(room.find_children("*", TRAPS[hazard], true, false).size(), 0)
	else:
		assert_eq(room.hazards.size(), 0)


func test_every_place_can_be_reached(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	var map := room.get_world_3d().navigation_map
	NavigationServer3D.map_force_update(map)
	var entrance := Ground.to_world(Ground.to_plane(room.entrance()))
	var goals: Array[Vector2] = [Vector2(0, -9), Vector2(-13.5, -8.5), Vector2(13.5, -8.5), Vector2(13.5, 8.5), Vector2(-13.5, 8.5)]
	for terrace in room.relief.terraces():
		goals.append(terrace.get_center())
	for goal in goals:
		var path := NavigationServer3D.map_get_path(map, entrance, Ground.to_world(goal), true)
		assert_gt(path.size(), 0)
		if path.size() > 0:
			assert_lt(Ground.to_plane(path[-1]).distance_to(goal), 1.0, "%s: %s" % [layout, goal])


func test_the_player_arrives_and_leaves_in_safety(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	for place in [Ground.to_plane(room.entrance()), Vector2(0, -9)]:
		assert_false(room.relief.is_icy(place))
		var space := PhysicsShapeQueryParameters3D.new()
		var body := SphereShape3D.new()
		body.radius = PLAYER_RADIUS
		space.shape = body
		space.transform.origin = Ground.to_world(place, 0.6)
		space.collision_mask = Room.WALL_LAYER | Room.EDGE_LAYER
		assert_true(room.get_world_3d().direct_space_state.intersect_shape(space).is_empty(), str(place))
	for hazard in room.hazards:
		assert_gt(Ground.to_plane(hazard.global_position).distance_to(Ground.to_plane(room.entrance())), 2.0)


func test_a_trap_is_seen_on_the_terrace_but_strikes_on_the_plane() -> void:
	var room := await _open(&"icicle_walk")
	for hazard in room.hazards:
		var height := room.relief.height_at(Ground.to_plane(hazard.global_position))
		assert_almost_eq(height, 1.6, 0.01)
		assert_almost_eq(hazard.get_node("Zone").global_position.y, 0.5, 0.01)
		assert_almost_eq(hazard.get_node("Warning").global_position.y, height + DangerMark.HEIGHT, 0.01)


func test_an_icicle_warns_before_it_falls() -> void:
	var trap: FallingIcicle = load("res://game/hazards/falling_icicle.tscn").instantiate()
	trap.closed_seconds = 0.05
	add_child_autofree(trap)
	watch_signals(trap)
	var ice: Node3D = trap.get_node("Icicle")
	await wait_until(func() -> bool: return trap.phase == HazardCycle.Phase.WARNING, 1.0)
	assert_true(trap.get_node("Warning").visible)
	assert_false(ice.visible, "it does not fall yet")
	await wait_until(func() -> bool: return ice.visible, 1.5)
	assert_eq(trap.phase, HazardCycle.Phase.WARNING)
	assert_gt(ice.position.y, 3.0)
	await wait_until(func() -> bool: return trap.phase == HazardCycle.Phase.OPEN, 1.0)
	assert_false(ice.visible, "it broke")
