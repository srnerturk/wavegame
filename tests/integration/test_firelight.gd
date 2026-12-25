extends GutTest
## Golden fires light every room. They are never mistaken for danger and never stand in the way.

const MOST_SHADOWS := 2
## Bodies cannot come closer to a wall than this.
const REACH := 0.55

var run: Run


func after_each() -> void:
	Run._sword = null
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _open(layout: StringName) -> Room:
	var room: Room = Run.LAYOUTS[layout].instantiate()
	add_child_autofree(room)
	return room


## The ground that the solid parts of something take up.
func _footprint(root: Node) -> Rect2:
	var print := Rect2()
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mesh is FloorSeal:
			continue
		var box := mesh.global_transform * mesh.get_aabb()
		var area := Rect2(box.position.x, box.position.z, box.size.x, box.size.z)
		print = area if print.size == Vector2.ZERO else print.merge(area)
	return print


## Red and orange hurt. A fire that only gives light stays golden.
func test_fires_are_golden_and_few_cast_shadows(layout: StringName = use_parameters(Run.LAYOUTS.keys())) -> void:
	var fires := _open(layout).candles()
	assert_eq(fires.size(), 4)
	for fire in fires:
		assert_gt(fire.light_color.g, fire.light_color.r * 0.6)
		assert_gt(fire.light_color.r, fire.light_color.b * 2.0)
		assert_true(fire.has_node("Flame"), "a light needs a flame")
	assert_lte(fires.filter(func(fire: CandleLight) -> bool: return fire.shadow_enabled).size(), MOST_SHADOWS)


func test_fires_stand_out_of_everybodys_way(layout: StringName = use_parameters(Run.LAYOUTS.keys())) -> void:
	var room := _open(layout)
	var walkable := Rect2(-room.size / 2.0, room.size).grow(-REACH)
	for fire in room.candles():
		var stand := _footprint(fire.get_node("Stand"))
		assert_false(walkable.intersects(stand), "%s at %s" % [fire.name, stand])
		for thing in room.get_children():
			if thing is Hazard:
				assert_false(_footprint(thing).intersects(stand), "%s stands in %s" % [fire.name, thing.name])


func test_a_fire_stands_on_the_ground(layout: StringName = use_parameters([&"rampart_terrace", &"frozen_yard", &"grand_stairs"])) -> void:
	var room := _open(layout)
	for fire in room.candles():
		var stand: Node3D = fire.get_node("Stand")
		assert_almost_eq(stand.global_position.y, room.relief.height_at(Ground.to_plane(stand.global_position)), 0.02, fire.name)


func test_every_body_stands_on_its_own_shade() -> void:
	Run._sword = Run.SWORDS[0]
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	assert_eq(run._player.find_children("*", "ContactShadow", true, false).size(), 1)
	var enemy: Enemy = load("res://game/enemies/runner.tscn").instantiate()
	enemy.prey = run._player
	run.add_child(enemy)
	var shade: ContactShadow = enemy.find_children("*", "ContactShadow", true, false)[0]
	assert_gt(shade.mesh.size.x, enemy.body_radius * 2.0)
	assert_eq(shade.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	assert_gt(ContactShadow.MATERIAL.get_shader_parameter("strength"), 0.2)


func test_stone_wears_a_shader_of_its_own(layout: StringName = use_parameters([&"open_hall", &"rampart_terrace"])) -> void:
	for part: String in ["Floor", "Walls"]:
		var shaders := []
		for mesh: MeshInstance3D in _open(layout).get_node("Shell/%s/Mesh" % part).find_children("*", "MeshInstance3D", true, false):
			for i in mesh.mesh.get_surface_count():
				shaders.append((mesh.get_surface_override_material(i) as ShaderMaterial).shader)
		assert_has(shaders, ToonLook.STONE_SHADER, part)
