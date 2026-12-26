extends GutTest
## What a fight relies on in every room, however it is decorated.

## In a room of the usual size, with the mist and the unlit shapes around it. A larger one may have more.
const MOST_TRIANGLES := 110000
const MOST_DECORATIVE_LIGHTS := 4
const OBSTACLES := ["pillar", "post", "divider", "frozen_guard", "fallen_case", "reading_table"]
const SCENERY := "res://content/models/dungeon/%s.glb"
## Rooms are 20 by 14 metres. Bodies cannot come closer to a wall than this.
const WALKABLE := Vector2(9.45, 6.45)
## The camera looks over the walls on these sides, so they must stay low.
const NEAR_WALLS := Vector2(9.7, 6.7)
const LOW := 1.05
## The tall walls behind the fight, with everything that hangs on them.
const FAR_WALLS := Vector2(9.0, 6.0)
## Taller than any body with its weapon raised.
const HEADROOM := 3.0


func _add(path: String) -> Node3D:
	var node: Node3D = load(path).instantiate()
	add_child_autofree(node)
	return node


func _meshes(root: Node) -> Array[Node]:
	return root.find_children("*", "MeshInstance3D", true, false)


## Every corner of the model, where it stands in the world.
func _points(root: Node) -> PackedVector3Array:
	var points := PackedVector3Array()
	for mesh: MeshInstance3D in _meshes(root):
		for i in mesh.mesh.get_surface_count():
			var corners: PackedVector3Array = mesh.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
			points.append_array(mesh.global_transform * corners)
	return points


func _bounds(points: PackedVector3Array) -> AABB:
	var bounds := AABB(points[0], Vector3.ZERO)
	for point in points:
		bounds = bounds.expand(point)
	return bounds


func test_a_room_stays_cheap_to_draw(layout: StringName = use_parameters(Run.LAYOUTS.keys())) -> void:
	var room: Room = Run.LAYOUTS[layout].instantiate()
	add_child_autofree(room)
	var triangles := 0
	for mesh: MeshInstance3D in _meshes(room):
		triangles += mesh.mesh.get_faces().size() / 3
	var share := room.size.x * room.size.y / (Room.USUAL_SIZE.x * Room.USUAL_SIZE.y)
	assert_lt(triangles, MOST_TRIANGLES * share, layout)
	var lights := room.find_children("*", "OmniLight3D", true, false).filter(
		func(light: Node) -> bool: return light.get_parent().name == "Decoration"
	)
	assert_between(lights.size(), 1, MOST_DECORATIVE_LIGHTS)


func test_an_obstacle_looks_as_big_as_it_is(kind: String = use_parameters(OBSTACLES)) -> void:
	var obstacle := _add("res://game/rooms/%s.tscn" % kind)
	var solid: CollisionShape3D = obstacle.get_node("Shape")
	var size := solid.shape.get_debug_mesh().get_aabb().size
	var seen := _bounds(_points(obstacle)).size
	assert_almost_eq(seen.x, size.x, 0.12, "width")
	assert_almost_eq(seen.z, size.z, 0.12, "depth")
	assert_almost_eq(seen.y, size.y, 0.2, "height")


func test_nothing_stands_where_bodies_walk() -> void:
	for point in _points(_add(SCENERY % "walls")):
		var is_inside := absf(point.x) < WALKABLE.x and absf(point.z) < WALKABLE.y
		if is_inside and point.y < HEADROOM:
			fail_test("a wall decoration reaches %s" % point)
			return
	assert_lt(_bounds(_points(_add(SCENERY % "floor"))).end.y, 0.01)


func test_walls_near_the_camera_stay_low() -> void:
	var highest := 0.0
	for point in _points(_add(SCENERY % "walls")):
		var is_near := point.x > NEAR_WALLS.x or point.z > NEAR_WALLS.y
		var is_far := point.x < -FAR_WALLS.x or point.z < -FAR_WALLS.y
		if is_near and not is_far:
			highest = maxf(highest, point.y)
	assert_between(highest, 0.8, LOW)


func test_only_danger_glows_red_or_orange(
	model: String = use_parameters(["walls", "floor", "far_town", "frozen_lantern", "pillar", "post", "divider", "portal", "hard_portal", "ramparts_walls", "ramparts_ground", "stairs_walls", "stairs_ground", "yard_walls", "yard_ground", "dais", "falling_icicle", "frozen_guard", "fire_basket", "fire_bowl", "library_walls", "library_floor", "library_glass", "library_deep", "library_portal", "library_hard_portal", "library_candelabrum", "library_lamp", "library_standing_case", "library_sage_walls", "library_sage_floor", "library_sage_glass", "crypt_walls", "crypt_floor", "crypt_far", "crypt_portal", "crypt_hall_walls", "crypt_hall_graves", "crypt_hall_far"])
) -> void:
	for mesh: MeshInstance3D in _meshes(_add(SCENERY % model)):
		for i in mesh.mesh.get_surface_count():
			if mesh.mesh.surface_get_material(i).resource_name.begins_with("glow"):
				for color: Color in mesh.mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]:
					if color.g < color.r * 0.6 and color.b < color.r:
						fail_test("%s glows %s" % [model, color])
						return
	pass_test("no warning colours")


func test_a_door_opens_by_sinking_its_gate() -> void:
	var door: Door = _add("res://game/rooms/shell.tscn").get_node("Door")
	assert_almost_eq(door.get_node("Gate").position.y, 0.0, 0.01)
	assert_false(door.get_node("Passage").visible)
	door.open()
	await wait_seconds(Door.OPEN_SECONDS + 0.1)
	assert_lt(door.get_node("Gate").position.y, -2.5)
	assert_true(door.get_node("Passage").visible)


func test_candlelight_wavers_without_going_out() -> void:
	var candle := CandleLight.new()
	candle.light_energy = 2.0
	add_child_autofree(candle)
	var least := INF
	var most := 0.0
	for i in 40:
		await wait_process_frames(1)
		least = minf(least, candle.light_energy)
		most = maxf(most, candle.light_energy)
	assert_lt(least, most)
	assert_between(least, 1.5, 2.5)
	assert_between(most, 1.5, 2.5)


func test_candles_give_off_pale_sparks_and_not_fire() -> void:
	var candle := CandleLight.new()
	add_child_autofree(candle)
	var embers: CPUParticles3D = candle.get_child(0)
	assert_true(embers.emitting)
	assert_lt(embers.amount, 10)
	assert_gt(embers.color.g, embers.color.r * 0.75)


func test_light_falls_from_every_window_to_the_floor() -> void:
	var decoration := _add("res://game/rooms/shell.tscn").get_node("Decoration")
	for window: String in ["Great", "North", "South"]:
		var pool: MeshInstance3D = decoration.get_node(window + "Pool")
		var shaft: MeshInstance3D = decoration.get_node(window + "Shaft")
		var spread := shaft.global_transform * shaft.get_aabb()
		assert_almost_eq(spread.position.y, 0.0, 0.1, window)
		assert_gt(spread.end.y, 2.5, window)
		assert_true(spread.intersects((pool.global_transform * pool.get_aabb()).grow(0.1)), window)
