extends GutTest
## The two rooms of the prologue: a vault whose sections open one after the other, and the gravedigger's hall.

const VAULT := &"crypt"
const HALL := &"crypt_hall"
const SECTIONS := 3
const LARGEST_RADIUS := 0.6
const PLAYER_RADIUS := 0.4
const NARROWEST := 1.6
## Two things this close are one obstacle: nobody can get between them.
const TOUCHING := 0.12
const AT_THE_SPOT := 0.5
const BOSS_RADIUS := 1.4
const DASH_LENGTH := Player.DASH_SPEED * Dash.ACTIVE_SECONDS


func after_each() -> void:
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _open(layout: StringName) -> Room:
	var room: Room = Run.LAYOUTS[layout].instantiate()
	add_child_autofree(room)
	await wait_physics_frames(3)
	return room


func _open_gate(room: Room) -> void:
	room.open_gate()
	await wait_physics_frames(3)


func _touches(room: Room, place: Vector2, radius: float, layers := Room.WALL_LAYER | Room.EDGE_LAYER) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var body := SphereShape3D.new()
	body.radius = radius
	query.shape = body
	query.transform.origin = Ground.to_world(place, radius + 0.1)
	query.collision_mask = layers
	return not room.get_world_3d().direct_space_state.intersect_shape(query).is_empty()


func _leads(room: Room, from: Vector2, to: Vector2, tolerance := AT_THE_SPOT) -> bool:
	var map := room.get_world_3d().navigation_map
	NavigationServer3D.map_force_update(map)
	var path := NavigationServer3D.map_get_path(map, Ground.to_world(from), Ground.to_world(to), true)
	return not path.is_empty() and Ground.to_plane(path[-1]).distance_to(to) <= tolerance


func _entries(room: Room, section: int) -> Array[Vector2]:
	var places: Array[Vector2] = []
	places.assign(room.lesson_entries(section).map(Ground.to_plane))
	return places


func _gates(room: Room) -> Array[IronGate]:
	var gates: Array[IronGate] = []
	gates.assign(room.find_children("*", "IronGate", false, false))
	return gates


func _spikes(room: Room) -> Spikes:
	return room.hazards[0]


## The ground each solid thing between the walls takes up.
func _obstacles(room: Room) -> Array[PackedVector2Array]:
	var found: Array[PackedVector2Array] = []
	for solid: CollisionShape3D in room.find_children("*", "CollisionShape3D", true, false):
		if not solid.get_parent() is StaticBody3D or room.get_node("Shell").is_ancestor_of(solid):
			continue
		var half: Vector3 = solid.shape.get_debug_mesh().get_aabb().size / 2.0
		var outline := PackedVector2Array()
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			outline.append(Ground.to_plane(solid.global_transform * Vector3(corner.x * half.x, 0, corner.y * half.z)))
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


func _bounds(root: Node) -> AABB:
	var bounds := AABB()
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var box := mesh.global_transform * mesh.get_aabb()
		bounds = box if bounds.size == Vector3.ZERO else bounds.merge(box)
	return bounds


func test_the_vault_is_long_and_the_hall_is_wide() -> void:
	assert_eq((await _open(VAULT)).size, Vector2(14, 40))
	assert_eq((await _open(HALL)).size, Vector2(22, 18))
	assert_eq(LayoutCatalog.HAZARDS[VAULT], LayoutCatalog.HazardKind.SPIKES)
	assert_eq(LayoutCatalog.HAZARDS[HALL], LayoutCatalog.HazardKind.NONE)


func test_a_section_can_only_be_reached_once_its_gate_is_open() -> void:
	var room := await _open(VAULT)
	var entrance := Ground.to_plane(room.entrance())
	for opened in SECTIONS:
		for section in range(1, SECTIONS + 1):
			for place in _entries(room, section):
				assert_eq(_leads(room, entrance, place), section <= opened + 1, "%s with %s gates open" % [place, opened])
		await _open_gate(room)


## From every place where somebody comes in to every spot where a body fits.
func test_every_free_spot_can_be_reached_once_all_gates_are_open(
	layout: StringName = use_parameters([VAULT, HALL])
) -> void:
	var room := await _open(layout)
	for gate in _gates(room):
		await _open_gate(room)
	var starts: Array[Vector2] = [Ground.to_plane(room.entrance()), EnemySpawner.BOSS_PLACE]
	for section in range(1, SECTIONS + 1):
		starts.append_array(_entries(room, section))
	var checked := 0
	var lost: Array[String] = []
	for x in range(-int(room.size.x / 2.0), int(room.size.x / 2.0) + 1):
		for y in range(-int(room.size.y / 2.0), int(room.size.y / 2.0) + 1):
			var goal := Vector2(x, y)
			if _touches(room, goal, LARGEST_RADIUS):
				continue
			checked += 1
			for start in starts:
				if not _leads(room, start, goal):
					lost.append("%s from %s" % [goal, start])
	assert_gt(checked, 200)
	assert_eq(lost, [] as Array[String])


func test_every_way_is_wide_or_closed(layout: StringName = use_parameters([VAULT, HALL])) -> void:
	var room := await _open(layout)
	for gate in _gates(room):
		await _open_gate(room)
	var things := _obstacles(room)
	for i in things.size():
		for j in i:
			var gap := _gap(things[i], things[j])
			assert_true(gap <= TOUCHING or gap >= NARROWEST, "%.2f m between %s and %s" % [gap, things[i][0], things[j][0]])


func test_a_gate_swings_open_and_an_open_vault_stays_open() -> void:
	var room := await _open(VAULT)
	var gates := _gates(room)
	assert_eq(gates.size(), SECTIONS - 1)
	var leaf: Node3D = gates[0].get_node("EastLeaf")
	var before := leaf.rotation.y
	room.open_gate()
	assert_true(gates[0].is_open)
	assert_false(gates[1].is_open, "one at a time")
	assert_gt(Ground.to_plane(gates[0].global_position).y, Ground.to_plane(gates[1].global_position).y, "from the south")
	await wait_seconds(IronGate.OPEN_SECONDS / 2.0)
	var halfway := absf(leaf.rotation.y - before)
	await wait_seconds(IronGate.OPEN_SECONDS / 2.0 + 0.2)
	assert_between(halfway, 0.1, absf(leaf.rotation.y - before) - 0.1, "one sees it move")
	assert_gt(absf(leaf.rotation.y - before), PI / 2.0)
	room.open_gate()
	room.open_gate()
	assert_true(gates[1].is_open)


func test_an_ordinary_room_has_no_gates_and_no_lessons() -> void:
	var room := await _open(&"open_hall")
	room.open_gate()
	assert_eq(room.lesson_entries(1), [] as Array[Vector3])
	assert_eq(room.maker_place(), room.guest_place())


func test_enemies_come_out_well_inside_their_section() -> void:
	var room := await _open(VAULT)
	assert_gte(_entries(room, 2).size(), 3)
	assert_gte(_entries(room, 3).size(), 18)
	assert_eq(room.lesson_entries(4), [] as Array[Vector3])
	for section in range(1, SECTIONS + 1):
		var places := _entries(room, section)
		for i in places.size():
			assert_false(_touches(room, places[i], LARGEST_RADIUS), str(places[i]))
			if section > 1:
				var gate := Ground.to_plane(_gates(room)[section - 2].global_position)
				assert_gt(places[i].distance_to(gate), 5.0, "%s is far from who comes in" % places[i])
			for j in i:
				assert_gte(places[i].distance_to(places[j]), 1.2, "%s and %s" % [places[i], places[j]])


func test_two_archers_stand_far_off_and_high_but_can_be_reached() -> void:
	var room := await _open(VAULT)
	var gate := Ground.to_plane(_gates(room)[1].global_position)
	for place in _entries(room, 3).slice(0, 2):
		assert_gt(room.relief.height_at(place), 0.4)
		assert_gt(place.distance_to(gate), 12.0)
	await _open_gate(room)
	await _open_gate(room)
	for place in _entries(room, 3).slice(0, 2):
		assert_true(_leads(room, gate, place))


func test_the_candle_maker_waits_beside_burning_candles_near_the_knight() -> void:
	var room := await _open(VAULT)
	room.awakening.fall_dark()
	var place := Ground.to_plane(room.maker_place())
	var knight := Ground.to_plane(room.entrance())
	assert_between(place.distance_to(knight), CandleMaker.HEARING_DISTANCE + 0.4, 6.5, "he is seen at once, but one has to walk")
	assert_true(_leads(room, knight, place + Vector2(1.5, 0)))
	assert_false(_touches(room, place, CandleMaker.RADIUS))
	assert_false(_touches(room, knight, PLAYER_RADIUS))
	var candles: Node3D = room.get_node("MakersCandles")
	assert_lt(Ground.to_plane(candles.global_position).distance_to(place), 1.2)
	var light: OmniLight3D = candles.get_node("Light")
	assert_true(light.is_visible_in_tree())
	for other: OmniLight3D in room.find_children("*", "OmniLight3D", true, false):
		if other == light or not other.is_visible_in_tree():
			continue
		var section_begins := _gates(room)[0].global_position.z
		assert_true(
			other.global_position.z + other.omni_range < section_begins + 10.0
			and other.global_position.z < section_begins, "%s outshines him" % other.get_path())


func test_nobody_gets_past_the_spikes_but_nobody_is_trapped() -> void:
	var room := await _open(VAULT)
	var spikes := _spikes(room)
	var zone: Vector3 = spikes.get_node("Zone").shape.size
	var middle := spikes.global_position.z
	assert_gte(zone.x, room.size.x, "from wall to wall")
	assert_lt(zone.z + PLAYER_RADIUS * 2.0, DASH_LENGTH - 1.0, "one dash is more than enough")
	var gate := _gates(room)[0].global_position.z
	for x: float in [-5.0, 0.0, 5.0]:
		for z: float in [middle - zone.z / 2.0 - 1.0, middle + zone.z / 2.0 + 1.0]:
			assert_false(_touches(room, Vector2(x, z), PLAYER_RADIUS + 0.2), "safe ground on both sides")
	assert_gt(middle - zone.z / 2.0 - gate, 1.6)
	assert_gt(room.entrance().z - middle - zone.z / 2.0, 4.0)
	assert_gt(room.maker_place().z - middle - zone.z / 2.0, CandleMaker.RADIUS + 1.0)
	assert_gte(spikes.warning_seconds, 0.9)
	assert_gte(spikes.closed_seconds, 1.0)


func test_every_gate_brings_light() -> void:
	var room := await _open(VAULT)
	room.awakening.fall_dark()
	room.open_gate()
	room.awakening._process(RoomAwakening.SECONDS)
	var after_first := room.awakening.brightness
	assert_gt(after_first, 0.2)
	room.open_gate()
	room.awakening._process(RoomAwakening.SECONDS)
	assert_between(room.awakening.brightness, after_first + 0.1, 0.9)


func test_the_hall_is_open_in_the_middle_for_somebody_big() -> void:
	var room := await _open(HALL)
	assert_true(room.hazards.is_empty())
	for x in range(-7, 8):
		for y in range(-5, 6):
			if (Vector2(x, y) / Vector2(7.5, 5.6)).length() <= 1.0:
				assert_false(_touches(room, Vector2(x, y), BOSS_RADIUS), str(Vector2(x, y)))
	assert_false(_touches(room, Ground.to_plane(room.entrance()), PLAYER_RADIUS))


func test_nobody_walks_through_the_earth_or_into_a_grave() -> void:
	var room := await _open(HALL)
	for mesh: MeshInstance3D in room.get_node("Graves").find_children("*", "MeshInstance3D", true, false):
		for corner in mesh.mesh.get_faces():
			var place := mesh.global_transform * corner
			var is_inside := absf(place.x) < room.size.x / 2.0 and absf(place.z) < room.size.y / 2.0
			if is_inside and absf(place.y) > 0.12 and not _touches(room, Ground.to_plane(place), 0.02):
				fail_test("%s can be walked through" % place)
				return
	pass_test("the edge is closed")


func test_the_way_out_is_a_stair_in_the_north(layout: StringName = use_parameters([VAULT, HALL])) -> void:
	var room := await _open(layout)
	var stairs := _bounds(room.get_node("Shell/Door/Portal"))
	assert_lt(stairs.position.z, -room.size.y / 2.0 - 2.0, "it goes on behind the wall")
	var gate: Node3D = room.get_node("Shell/Door/Gate")
	assert_gt(_bounds(gate).position.z, stairs.position.z + 2.0, "one sees it through the bars")
	assert_true(room.get_node("Shell/Door/StairLight").is_visible_in_tree())


func test_things_look_as_big_as_they_are(scene: String = use_parameters(["sarcophagus", "makers_candles"])) -> void:
	var thing: Node3D = load("res://game/rooms/%s.tscn" % scene).instantiate()
	add_child_autofree(thing)
	var seen := _bounds(thing.get_node("Mesh")).size
	var solid: CollisionShape3D = thing.get_node("Shape")
	assert_almost_eq(seen.x, solid.shape.size.x, 0.15)
	assert_almost_eq(seen.z, solid.shape.size.z, 0.15)


func test_a_dais_is_as_high_and_wide_as_the_ground_it_raises() -> void:
	var dais: Node3D = load("res://game/rooms/burial_dais.tscn").instantiate()
	add_child_autofree(dais)
	var top: RaisedGround = dais.get_node("RaisedTop")
	var stairs: RaisedGround = dais.get_node("RaisedStairs")
	var seen := _bounds(dais.get_node("Mesh"))
	assert_almost_eq(seen.size.x, top.size.x, 0.12)
	assert_almost_eq(seen.size.z, top.size.y + stairs.size.y, 0.12)
	assert_almost_eq(seen.end.y, top.height, 0.05)


func test_a_gate_looks_as_big_as_it_is() -> void:
	var gate: IronGate = load("res://game/rooms/iron_gate.tscn").instantiate()
	add_child_autofree(gate)
	for side: String in ["East", "West"]:
		var seen := _bounds(gate.get_node(side + "/Mesh"))
		var solid: CollisionShape3D = gate.get_node(side + "/Shape")
		assert_almost_eq(seen.size.x, solid.shape.size.x, 0.1)
		assert_almost_eq(seen.size.z, solid.shape.size.z, 0.1)
		assert_almost_eq(seen.get_center().x, solid.global_position.x, 0.1)


## From where to where: through a gate from beside it, and down from a dais to the door.
const WAYS: Array[Array] = [
	[Vector2(6.0, -6.2), Vector2(6.0, -2.4)], [Vector2(-6.0, -6.2), Vector2(-6.0, -2.4)],
	[Vector2(5.8, 4.8), Vector2(5.8, 8.4)], [Vector2(-5.8, 8.4), Vector2(-5.8, 4.8)],
	[Vector2(5.35, -18.6), Vector2(1.0, -18.4)], [Vector2(-1.0, -18.4), Vector2(-5.35, -18.6)],
]


func test_the_widest_body_gets_around_every_corner() -> void:
	var room := await _open(VAULT)
	_spikes(room).process_mode = Node.PROCESS_MODE_DISABLED
	await _open_gate(room)
	await _open_gate(room)
	var walkers: Dictionary[Enemy, Vector2] = {}
	for way in WAYS:
		walkers[_send(way[0], way[1])] = way[1]
	await wait_seconds(7.0)
	for walker in walkers:
		var place := Ground.to_plane(walker.global_position)
		assert_lt(place.distance_to(walkers[walker]), 2.0, "on the way to %s it stops at %s" % [walkers[walker], place])


func _send(from: Vector2, to: Vector2) -> Enemy:
	var prey := Node3D.new()
	prey.position = Ground.to_world(to)
	add_child_autofree(prey)
	var enemy: Enemy = EnemySpawner.SCENES[EnemyCatalog.SHIELDBEARER].instantiate()
	enemy.prey = prey
	enemy.position = Ground.to_world(from)
	add_child_autofree(enemy)
	enemy.collision_mask = Room.WALL_LAYER | Room.EDGE_LAYER
	enemy._emerging_seconds = Enemy.EMERGE_SECONDS
	return enemy
