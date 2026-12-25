extends GutTest
## The rooms of the broken palace: all different in plan, open in some places, and passable to their last corner.

const Hazards := LayoutCatalog.HazardKind
const TERRACE := &"throne_terrace"
const SIZES: Dictionary[StringName, Vector2] = {
	&"marble_court": Vector2(24, 16),
	&"long_gallery": Vector2(30, 12),
	&"windy_passage": Vector2(30, 12),
	&"pennant_court": Vector2(24, 16),
	&"broken_bridge": Vector2(28, 18),
	&"pendulum_yard": Vector2(22, 20),
	&"ring_terrace": Vector2(22, 20),
	&"throne_stairs": Vector2(28, 18),
	TERRACE: Vector2(24, 16),
}
const HAZARDS: Dictionary[StringName, Hazards] = {
	&"windy_passage": Hazards.WIND, &"pennant_court": Hazards.WIND, &"ring_terrace": Hazards.WIND,
	&"pendulum_yard": Hazards.BALLS, &"throne_stairs": Hazards.BALLS,
}
const NARROWEST := 1.6
## Two things this close are one obstacle: nobody can get between them.
const TOUCHING := 0.12
## Packs appear along the walls and need this much ground.
const RIM := 2.4
const PLAYER_RADIUS := 0.5
const LARGEST_RADIUS := 0.6
const BALL_RADIUS := 0.75
## Paths end a little away from walls. From there every blow still reaches the spot.
const AT_THE_SPOT := 0.5
## A candle that floats over a gap would be this close to it.
const BESIDE_GAP := 0.15

var layouts := SIZES.keys()


func after_each() -> void:
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _open(layout: StringName) -> Room:
	var room: Room = Run.LAYOUTS[layout].instantiate()
	add_child_autofree(room)
	await wait_physics_frames(3)
	return room


func _touches(room: Room, place: Vector2, radius: float, layers: int, height := 0.0) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var body := SphereShape3D.new()
	body.radius = radius
	query.shape = body
	query.transform.origin = Ground.to_world(place, height)
	query.collision_mask = layers
	return not room.get_world_3d().direct_space_state.intersect_shape(query).is_empty()


## Floor below, and nothing in the way of a body.
func _is_free(room: Room, place: Vector2, radius: float) -> bool:
	return (
		_touches(room, place, 0.05, Room.FLOOR_LAYER)
		and not _touches(
			room, place, radius, Room.WALL_LAYER | Room.EDGE_LAYER | Room.BROKEN_LAYER, radius + 0.1))


## Where enemies come out, all the way around.
func _entry_places(room: Room) -> Array[Vector2]:
	var half := room.size / 2.0 - Vector2.ONE * EnemySpawner.WALL_DISTANCE
	var places: Array[Vector2] = []
	for x in range(ceili(-half.x), floori(half.x) + 1):
		places.append_array([Vector2(x, -half.y), Vector2(x, half.y)])
	for y in range(ceili(-half.y), floori(half.y) + 1):
		places.append_array([Vector2(-half.x, y), Vector2(half.x, y)])
	return places


func _parapets(room: Room) -> Array[Parapet]:
	var found: Array[Parapet] = []
	found.assign(room.find_children("*", "Parapet", true, false))
	return found


## The ground each solid thing in the room takes up.
func _obstacles(room: Room) -> Array[PackedVector2Array]:
	var found: Array[PackedVector2Array] = []
	for solid: CollisionShape3D in room.find_children("*", "CollisionShape3D", true, false):
		if not solid.get_parent() is StaticBody3D or room.get_node("Shell").is_ancestor_of(solid):
			continue
		var half: Vector3 = solid.shape.size / 2.0
		var outline := PackedVector2Array()
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			outline.append(Ground.to_plane(solid.global_transform * Vector3(corner.x * half.x, 0, corner.y * half.z)))
		found.append(outline)
	return found


## How wide the way between two things is. The deep of a pit is no way.
func _gap(room: Room, a: PackedVector2Array, b: PackedVector2Array) -> float:
	if not Geometry2D.intersect_polygons(a, b).is_empty():
		return 0.0
	var least := INF
	var middle := Vector2.ZERO
	for i in a.size():
		for j in b.size():
			var ends := Geometry2D.get_closest_points_between_segments(
				a[i], a[(i + 1) % a.size()], b[j], b[(j + 1) % b.size()])
			if ends[0].distance_to(ends[1]) < least:
				least = ends[0].distance_to(ends[1])
				middle = (ends[0] + ends[1]) / 2.0
	return least if _touches(room, middle, 0.05, Room.FLOOR_LAYER) else INF


## Those that stand free in the room, and not at its end.
func _is_inside(room: Room, outline: PackedVector2Array) -> bool:
	return Array(outline).all(func(corner: Vector2) -> bool:
		return absf(corner.x) < room.size.x / 2.0 - 0.01 and absf(corner.y) < room.size.y / 2.0 - 0.01)


func test_a_room_has_its_size_and_holds_the_danger_it_is_known_for(
	layout: StringName = use_parameters(layouts)
) -> void:
	var room := await _open(layout)
	var known: Hazards = HAZARDS.get(layout, Hazards.NONE)
	assert_eq(room.size, SIZES[layout])
	assert_eq(LayoutCatalog.HAZARDS[layout], known)
	assert_eq(room.hazards.is_empty(), known == Hazards.NONE)
	for hazard in room.hazards:
		assert_true(hazard is Wind if known == Hazards.WIND else hazard is SwingingBall)


func test_no_room_is_open_all_around(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	var broken := 0.0
	var ends := (room.size.x + room.size.y) * 2.0
	for parapet in _parapets(room):
		broken += parapet.pieces.count("~") * Parapet.PIECE
	if room.has_node("WestPit") or layout == &"ring_terrace":
		ends += 32.0
	assert_gte(broken, 8.0, "enough to aim for")
	assert_lte(broken, ends * 0.3)
	assert_false(room.broken_edges.is_empty())


## A narrower gap would hold a large body fast, or shelter a small one.
func test_every_way_is_wide_or_closed(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	var things := _obstacles(room)
	for i in things.size():
		for j in i:
			var gap := _gap(room, things[i], things[j])
			assert_true(
				gap <= TOUCHING or gap >= NARROWEST,
				"%s: %.2f m between %s and %s" % [layout, gap, things[i][0], things[j][0]])


func test_the_rim_is_free_for_those_who_arrive(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	for outline in _obstacles(room):
		if not _is_inside(room, outline) or layout == TERRACE:
			continue
		for corner in outline:
			var to_wall := room.size / 2.0 - corner.abs()
			assert_gte(minf(to_wall.x, to_wall.y), RIM, "%s: %s" % [layout, corner])
	for place in _entry_places(room):
		var is_at_dais := layout == &"throne_stairs" and place.x < -13.0 and absf(absf(place.y) - 4.5) < 0.8
		assert_true(is_at_dais or _is_free(room, place, 0.4), "%s: %s" % [layout, place])


## From every place where somebody comes in to every spot where a body fits.
func test_every_free_spot_can_be_reached_from_every_side(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	_check_the_ways(room, layout)


func _check_the_ways(room: Room, layout: StringName) -> void:
	var map := room.get_world_3d().navigation_map
	NavigationServer3D.map_force_update(map)
	var lost: Array[String] = []
	var entrance := Ground.to_plane(room.entrance())
	for place in _entry_places(room):
		if _is_free(room, place, 0.4) and not _leads(map, place, entrance, 0.3):
			lost.append("the entrance from %s" % place)
	var starts: Array[Vector2] = [entrance]
	for place: Vector2 in [Vector2(0, -1), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, -1), Vector2(1, 1)]:
		starts.append(place * (room.size / 2.0 - Vector2.ONE * EnemySpawner.WALL_DISTANCE))
	var checked := 0
	var half := room.size / 2.0 + Vector2.ONE * 4.0
	for x in range(-int(half.x), int(half.x) + 1):
		for y in range(-int(half.y), int(half.y) + 1):
			var goal := Vector2(x, y)
			if not _is_free(room, goal, LARGEST_RADIUS):
				continue
			checked += 1
			for start in starts:
				if not _leads(map, start, goal, AT_THE_SPOT):
					lost.append("%s from %s" % [goal, start])
	assert_gt(checked, 180)
	assert_eq(lost, [] as Array[String], layout)


func _leads(map: RID, from: Vector2, to: Vector2, tolerance: float) -> bool:
	var path := NavigationServer3D.map_get_path(map, Ground.to_world(from), Ground.to_world(to), true)
	return not path.is_empty() and Ground.to_plane(path[-1]).distance_to(to) <= tolerance


func test_the_player_arrives_and_leaves_in_safety(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	var entrance := Ground.to_plane(room.entrance())
	var door := Vector2(0.0, 0.8 - room.size.y / 2.0)
	for place: Vector2 in [entrance, door, door + Vector2(5, 0)]:
		assert_true(_is_free(room, place, PLAYER_RADIUS), str(place))
		for hazard in room.hazards:
			if hazard is SwingingBall:
				assert_gt(_distance_to_way(hazard, place), BALL_RADIUS + PLAYER_RADIUS + 0.5, hazard.name)


func _way_of(ball: SwingingBall) -> Array[Vector2]:
	return [
		Ground.to_plane(ball.to_global(Vector3.LEFT * ball.reach)),
		Ground.to_plane(ball.to_global(Vector3.RIGHT * ball.reach)),
	]


func _distance_to_way(ball: SwingingBall, place: Vector2) -> float:
	var way := _way_of(ball)
	return Geometry2D.get_closest_point_to_segment(place, way[0], way[1]).distance_to(place)


func test_a_candle_stands_on_stone_and_in_nobodys_way(layout: StringName = use_parameters(layouts)) -> void:
	var room := await _open(layout)
	for light: Node3D in room.awakening.votives() + room.awakening.fires:
		var place := Ground.to_plane(light.global_position)
		for parapet in _parapets(room):
			for gap in parapet.gaps():
				var aside := absf((place - gap.middle).dot(gap.outward.orthogonal())) - gap.width / 2.0
				var beyond := -gap.distance_to(place)
				assert_false(aside < BESIDE_GAP and beyond > -0.4 and beyond < 1.2, "%s: %s" % [layout, place])
		var to_wall := room.size / 2.0 - place.abs()
		assert_lt(minf(to_wall.x, to_wall.y), 1.2, "%s: %s" % [layout, place])


## Wind without a gap ahead of it would only be a nuisance.
func test_a_wind_leads_to_a_gap_and_shows_itself(
	layout: StringName = use_parameters([&"windy_passage", &"pennant_court", &"ring_terrace"])
) -> void:
	var room := await _open(layout)
	var head_starts := []
	for wind: Wind in room.hazards:
		var way := Ground.to_plane(wind.global_basis.x).normalized()
		var end := Ground.to_plane(wind.global_position) + way * (wind.area.x / 2.0 - 0.6)
		assert_almost_eq(room.broken_edges.way_over(end, way, true), way, Vector2.ONE * 0.01, wind.name)
		assert_gte(wind.pennants.size(), 2)
		for pennant in wind.pennants:
			assert_almost_eq(Ground.to_plane(pennant.global_basis.x).normalized(), way, Vector2.ONE * 0.01)
		assert_does_not_have(head_starts, wind.head_start_seconds)
		assert_lt(wind.head_start_seconds, wind.closed_seconds, "its first warning is whole")
		head_starts.append(wind.head_start_seconds)


func test_a_ball_swings_freely_and_throws_into_a_gap(
	layout: StringName = use_parameters([&"pendulum_yard", &"throne_stairs"])
) -> void:
	var room := await _open(layout)
	for ball: SwingingBall in room.hazards:
		var way := _way_of(ball)
		var outward := (way[1] - way[0]).normalized()
		assert_almost_eq(room.broken_edges.way_over(way[1], outward, true), outward, Vector2.ONE * 0.01, ball.name)
		for step in 21:
			var place := way[0].lerp(way[1], step / 20.0)
			assert_true(_is_free(room, place, BALL_RADIUS), "%s: %s" % [ball.name, place])


func test_the_bridge_is_narrow_and_open_on_both_sides() -> void:
	var room := await _open(&"broken_bridge")
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT]:
		assert_eq(room.broken_edges.way_over(side * 1.2, side, false), side)
		assert_false(_touches(room, side * 6.0, 0.3, Room.FLOOR_LAYER), "the deep")
		assert_true(_is_free(room, side * 1.3, LARGEST_RADIUS), "two of them can pass each other")


func test_the_way_around_the_ring_is_open_but_not_the_middle() -> void:
	var room := await _open(&"ring_terrace")
	assert_false(_touches(room, Vector2.ZERO, 0.3, Room.FLOOR_LAYER))
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		assert_ne(room.broken_edges.way_over(-side * 5.0, side, false), Vector2.ZERO)
	var map := room.get_world_3d().navigation_map
	NavigationServer3D.map_force_update(map)
	var path := NavigationServer3D.map_get_path(map, Vector3(-7, 0, 0), Vector3(7, 0, 0), true)
	for point in path:
		assert_gt(maxf(absf(point.x), absf(point.z)), 4.0)


## What one sees of a pit must be a pit.
func test_no_tile_lies_over_a_pit(layout: StringName = use_parameters([&"broken_bridge", &"ring_terrace"])) -> void:
	var room := await _open(layout)
	for mesh: MeshInstance3D in room.get_node("Shell/Floor/Mesh").find_children("*", "MeshInstance3D", true, false):
		var corners := mesh.mesh.get_faces()
		for i in range(0, corners.size(), 3):
			var middle := Ground.to_plane(mesh.global_transform * ((corners[i] + corners[i + 1] + corners[i + 2]) / 3.0))
			var is_over_floor := _touches(room, middle, 0.08, Room.FLOOR_LAYER)
			if not is_over_floor:
				fail_test("%s has a tile at %s" % [layout, middle])
				return
	pass_test("the pits are open")


func test_the_throne_stood_higher_than_the_hall() -> void:
	var room := await _open(&"throne_stairs")
	assert_almost_eq(room.relief.height_at(Vector2(-12, 0)), 1.2, 0.01)
	assert_between(room.relief.height_at(Vector2(-7.5, 0)), 0.4, 0.8)
	assert_eq(room.relief.height_at(Vector2(-3, 0)), 0.0)


func test_the_boss_finds_an_edge_nearby_from_anywhere() -> void:
	var room := await _open(TERRACE)
	var sides := {}
	var gaps: Array[BrokenEdges.Gap] = []
	for parapet in _parapets(room):
		gaps.append_array(parapet.gaps())
	for gap in gaps:
		sides[gap.outward.round()] = true
	assert_gte(sides.size(), 2)
	for x in range(-11, 12):
		for y in range(-7, 8):
			var nearest := gaps.map(func(gap: BrokenEdges.Gap) -> float: return gap.middle.distance_to(Vector2(x, y)))
			assert_lt(nearest.min(), ThroneCharge.LONGEST_RUN)
	for outline in _obstacles(room):
		assert_false(_is_inside(room, outline), "nothing stands in the middle")


const PIT_ROOMS: Dictionary[StringName, Array] = {
	# From where to where: around the end of a long balustrade, which is where a wide body used to get stuck.
	&"broken_bridge": [
		[Vector2(10.6, 0), Vector2(4.4, -4)], [Vector2(10.6, 0), Vector2(4.4, 4)],
		[Vector2(-10.6, 0), Vector2(-4.4, -4)], [Vector2(-10.6, 0), Vector2(-4.4, 4)],
		[Vector2(1.4, 0), Vector2(8, -4)], [Vector2(-1.4, 0), Vector2(-8, 4)],
	],
	&"ring_terrace": [
		[Vector2(4.6, 0), Vector2(-2, -5)], [Vector2(4.6, 0), Vector2(-2, 5)],
		[Vector2(-4.6, 0), Vector2(2, -5)], [Vector2(0, 4.6), Vector2(5, -2)],
		[Vector2(0, -4.6), Vector2(-5, 2)], [Vector2(-8.16, -7.57), Vector2(4.4, -4)],
	],
	TERRACE: [
		[Vector2(-7.4, 11), Vector2(-11, 7)], [Vector2(7.4, 11), Vector2(11, 7)],
		[Vector2(15, 3.4), Vector2(11, 7)], [Vector2(-15, -3.4), Vector2(-11, -7)],
	],
}


func test_the_widest_body_gets_around_every_corner(layout: StringName = use_parameters(PIT_ROOMS.keys())) -> void:
	var room := await _open(layout)
	for hazard in room.hazards:
		hazard.process_mode = Node.PROCESS_MODE_DISABLED
	var walkers: Dictionary[Enemy, Vector2] = {}
	for way: Array in PIT_ROOMS[layout]:
		for side: float in [-1.0, 1.0]:
			walkers[_send(way[0], way[1], side)] = way[1]
	await wait_seconds(6.0)
	for walker in walkers:
		var place := Ground.to_plane(walker.global_position)
		assert_lt(place.distance_to(walkers[walker]), 2.0, "%s: from there to %s it stops at %s" % [layout, walkers[walker], place])


func _send(from: Vector2, to: Vector2, detour_side: float) -> Enemy:
	var prey := Node3D.new()
	prey.position = Ground.to_world(to)
	add_child_autofree(prey)
	var enemy: Enemy = EnemySpawner.SCENES[EnemyCatalog.SHIELDBEARER].instantiate()
	enemy.prey = prey
	enemy.position = Ground.to_world(from)
	add_child_autofree(enemy)
	enemy.collision_mask = Room.WALL_LAYER | Room.EDGE_LAYER | Room.BROKEN_LAYER
	enemy._detour_side = detour_side
	enemy._emerging_seconds = Enemy.EMERGE_SECONDS
	return enemy
