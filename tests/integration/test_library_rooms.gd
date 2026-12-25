extends GutTest
## The rooms of the third chapter: all different in plan, none with a corner to hide or get stuck in.

const Hazards := LayoutCatalog.HazardKind
const LAYOUTS: Dictionary[StringName, Hazards] = {
	&"drowned_aisles": Hazards.NONE,
	&"spiked_stacks": Hazards.SPIKES,
	&"spiked_reading_room": Hazards.SPIKES,
	&"falling_shelves": Hazards.SHELVES,
	&"leaning_stacks": Hazards.SHELVES,
	&"dark_archive": Hazards.SHELVES,
	&"black_water": Hazards.SPIKES,
	&"sage_hall": Hazards.NONE,
}
const DIM: Array[StringName] = [&"dark_archive", &"black_water"]
const NARROWEST := 1.6
## Two things this close are one obstacle: nobody can get between them.
const TOUCHING := 0.12
## Packs appear along the walls and need this much ground.
const EDGE := 2.4
const PLAYER_RADIUS := 0.5
## Bookcases and pilasters may lean this far out of the walls.
const CARVING := 0.75
const DOOR := Vector2(0.0, 0.8)

var layouts := LAYOUTS.keys()


func after_each() -> void:
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _open(layout: StringName) -> Room:
	var room: Room = Run.LAYOUTS[layout].instantiate()
	add_child_autofree(room)
	await wait_physics_frames(3)
	return room


func _walls_to(room: Room, place: Vector2) -> float:
	var gap := room.size / 2.0 - place.abs()
	return minf(gap.x, gap.y)


## The ground each solid thing between the walls takes up.
func _obstacles(room: Room) -> Array[PackedVector2Array]:
	var found: Array[PackedVector2Array] = []
	for solid: CollisionShape3D in room.find_children("*", "CollisionShape3D", true, false):
		if not solid.get_parent() is StaticBody3D or room.get_node("Shell").is_ancestor_of(solid):
			continue
		var outline := PackedVector2Array()
		if solid.shape is BoxShape3D:
			var half: Vector3 = solid.shape.size / 2.0
			for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				outline.append(Ground.to_plane(solid.global_transform * Vector3(corner.x * half.x, 0, corner.y * half.z)))
		else:
			for i in 24:
				var side: Vector2 = Vector2.from_angle(TAU * i / 24) * solid.shape.radius
				outline.append(Ground.to_plane(solid.global_transform * Vector3(side.x, 0, side.y)))
		found.append(outline)
	return found


func _gap(a: PackedVector2Array, b: PackedVector2Array) -> float:
	if not Geometry2D.intersect_polygons(a, b).is_empty():
		return 0.0
	var least := INF
	for i in a.size():
		for j in b.size():
			var ends := Geometry2D.get_closest_points_between_segments(
				a[i], a[(i + 1) % a.size()], b[j], b[(j + 1) % b.size()])
			least = minf(least, ends[0].distance_to(ends[1]))
	return least


func _is_free(room: Room, place: Vector2, radius: float) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var body := SphereShape3D.new()
	body.radius = radius
	query.shape = body
	query.transform.origin = Ground.to_world(place, radius + 0.1)
	query.collision_mask = Room.WALL_LAYER | Room.EDGE_LAYER
	return room.get_world_3d().direct_space_state.intersect_shape(query).is_empty()


func test_a_room_holds_the_trap_it_is_known_for(layout: StringName = use_parameters(layouts)) -> void:
	assert_eq(LayoutCatalog.HAZARDS[layout], LAYOUTS[layout])
	var room := await _open(layout)
	assert_eq(room.size, Vector2(26, 18) if layout == &"sage_hall" else Vector2(24, 16))
	for hazard in room.hazards:
		assert_true(hazard is Spikes if LAYOUTS[layout] == Hazards.SPIKES else hazard is FallingShelf)
	if LAYOUTS[layout] == Hazards.NONE:
		assert_eq(room.hazards.size(), 0)
	else:
		assert_between(room.hazards.size(), 4, 6)


func test_there_are_candles_to_light(layout: StringName = use_parameters(layouts)) -> void:
	assert_between((await _open(layout)).candelabra().size(), 4, 6)


## A narrower gap would hold a large body fast, or shelter a small one.
func test_every_gap_is_wide_or_closed(layout: StringName = use_parameters(layouts)) -> void:
	var things := _obstacles(await _open(layout))
	assert_gte(things.size(), 4)
	for i in things.size():
		for j in i:
			var gap := _gap(things[i], things[j])
			assert_true(gap <= TOUCHING or gap >= NARROWEST, "%s: %.2f m between %s and %s" % [layout, gap, things[i][0], things[j][0]])


func test_the_walls_are_free_for_those_who_arrive(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	for outline in _obstacles(room):
		for corner in outline:
			assert_gte(_walls_to(room, corner), EDGE, "%s: %s" % [layout, corner])


## Every spot where a body fits, not only the corners.
func test_every_free_spot_can_be_reached_from_every_side(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	var map := room.get_world_3d().navigation_map
	NavigationServer3D.map_force_update(map)
	var half := room.size / 2.0
	var starts: Array[Vector2] = [
		Ground.to_plane(room.entrance()), Vector2(0, 0.8 - half.y), Vector2(0.8 - half.x, 0), Vector2(half.x - 0.8, 0)]
	var lost: Array[String] = []
	var checked := 0
	for x in range(ceili(1.0 - half.x), floori(half.x)):
		for y in range(ceili(1.0 - half.y), floori(half.y)):
			var goal := Vector2(x, y)
			if not _is_free(room, goal, 0.6):
				continue
			checked += 1
			for start in starts:
				var path := NavigationServer3D.map_get_path(map, Ground.to_world(start), Ground.to_world(goal), true)
				if path.is_empty() or Ground.to_plane(path[-1]).distance_to(goal) > 0.3:
					lost.append("%s from %s" % [goal, start])
	assert_gt(checked, 200)
	assert_eq(lost, [] as Array[String], layout)


func test_the_player_arrives_and_leaves_in_safety(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	var entrance := Ground.to_plane(room.entrance())
	var door := Vector2(0.0, DOOR.y - room.size.y / 2.0)
	for place: Vector2 in [entrance, door, door + Vector2(5, 0)]:
		assert_true(_is_free(room, place, PLAYER_RADIUS), str(place))
	var arrival := PackedVector2Array()
	for i in 24:
		arrival.append(entrance + Vector2.from_angle(TAU * i / 24) * PLAYER_RADIUS)
	for hazard in room.hazards:
		assert_gt(_gap(arrival, _zone(hazard)), 0.5, hazard.name)


func _zone(hazard: Hazard) -> PackedVector2Array:
	var solid: CollisionShape3D = hazard.get_node("Zone")
	var half: Vector3 = solid.shape.size / 2.0
	var outline := PackedVector2Array()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		outline.append(Ground.to_plane(solid.global_transform * Vector3(corner.x * half.x, 0, corner.y * half.z)))
	return outline


func test_traps_never_share_their_ground_or_bury_a_candle(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	var things := _obstacles(room)
	for i in room.hazards.size():
		var zone := _zone(room.hazards[i])
		for j in i:
			assert_true(Geometry2D.intersect_polygons(zone, _zone(room.hazards[j])).is_empty(), "%s in %s" % [i, j])
		for outline in things:
			assert_true(Geometry2D.intersect_polygons(zone, outline).is_empty(), "%s: %s" % [room.hazards[i].name, outline[0]])


## A head start longer than the rest would cut the first warning short.
func test_shelves_take_turns_and_always_warn_in_full(
	layout: StringName = use_parameters([&"falling_shelves", &"leaning_stacks", &"dark_archive"])
) -> void:
	var head_starts := []
	for shelf: FallingShelf in (await _open(layout)).hazards:
		assert_does_not_have(head_starts, shelf.head_start_seconds)
		assert_lt(shelf.head_start_seconds, shelf.closed_seconds)
		head_starts.append(shelf.head_start_seconds)


## The candles are worth more there. A warning glows by itself and needs no light.
func test_the_last_rooms_begin_much_darker() -> void:
	var usual := (await _open(&"reading_hall")).awakening
	usual.fall_dark()
	for layout in DIM:
		var dim := (await _open(layout)).awakening
		dim.fall_dark()
		assert_lt(dim.light_share, usual.light_share * 0.7, layout)
		assert_lt(dim.fires[0].strength, usual.fires[0].strength * 0.7, layout)
		dim.follow(1.0)
		dim._process(RoomAwakening.SECONDS * 2.0)
		assert_almost_eq(dim.light_share, 1.0, 0.001, "it lights up like any other room")


func test_the_sage_has_an_empty_middle_and_six_candles_around_it() -> void:
	var room := await _open(&"sage_hall")
	var stands := room.candelabra()
	assert_eq(stands.size(), 6)
	assert_eq(_obstacles(room).size(), 6, "nothing else stands there")
	for stand in stands:
		var place := Ground.to_plane(stand.global_position)
		assert_between(place.length(), 6.0, 7.0)
		assert_gt(_walls_to(room, place), 1.5)
	var water: ShallowWater = room.find_children("*", "ShallowWater", true, false)[0]
	assert_eq(water.size, room.size)


func test_nothing_in_the_larger_hall_stands_where_bodies_walk() -> void:
	var room := await _open(&"sage_hall")
	var walkable := room.size / 2.0 - Vector2.ONE * CARVING
	var highest_near := 0.0
	for mesh: MeshInstance3D in room.get_node("Shell/Walls/Mesh").find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			for corner: Vector3 in mesh.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
				var place := mesh.global_transform * corner
				if absf(place.x) < walkable.x and absf(place.z) < walkable.y and place.y < 3.0:
					fail_test("a wall decoration reaches %s" % place)
					return
				var is_far := place.x < -12.0 or place.z < -8.0
				if (place.x > 12.7 or place.z > 8.7) and not is_far:
					highest_near = maxf(highest_near, place.y)
	assert_between(highest_near, 0.8, 1.2, "a few books may lie on the low walls")
