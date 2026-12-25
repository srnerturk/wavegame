extends GutTest
## The trial hall begins in the dark and lights up while the fight is won. Danger stays plain to see.

var run: Run


func after_each() -> void:
	Run._sword = null
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _hall() -> Room:
	var room: Room = Run.LAYOUTS[&"open_hall"].instantiate()
	add_child_autofree(room)
	return room


func _lit(room: Room) -> int:
	return room.awakening.votives().filter(
		func(votive: VotiveCandles) -> bool: return votive.is_lit).size()


## Lets the light follow without waiting for it.
func _settle(room: Room) -> void:
	room.awakening._process(RoomAwakening.SECONDS * 2.0)


func test_a_hall_that_nobody_fights_in_is_lit() -> void:
	var room := _hall()
	assert_eq(room.awakening.brightness, 1.0, "the menu shows it too")
	assert_eq(_lit(room), room.awakening.votives().size())


func test_the_fight_begins_in_the_dark() -> void:
	var room := _hall()
	room.awakening.fall_dark()
	assert_eq(_lit(room), 0)
	assert_eq(room.awakening.brightness, 0.0)
	assert_between(room.awakening.light_share, 0.25, 0.7, "dark, but never blind")
	assert_eq(room.awakening.light_share, room.awakening.darkest)


func test_candles_catch_fire_one_after_the_other() -> void:
	var room := _hall()
	var all := room.awakening.votives().size()
	assert_gte(all, 6)
	room.awakening.fall_dark()
	room.awakening.follow(0.5)
	_settle(room)
	assert_eq(_lit(room), floori(all * 0.5))
	room.awakening.follow(1.0)
	_settle(room)
	assert_eq(_lit(room), all)
	assert_almost_eq(room.awakening.light_share, 1.0, 0.001)


func test_light_that_was_won_is_never_lost() -> void:
	var room := _hall()
	room.awakening.fall_dark()
	room.awakening.follow(0.6)
	room.awakening.follow(0.2)
	_settle(room)
	assert_almost_eq(room.awakening.brightness, 0.6, 0.001)


func test_the_light_grows_and_does_not_jump() -> void:
	var room := _hall()
	room.awakening.fall_dark()
	room.awakening.follow(1.0)
	room.awakening._process(RoomAwakening.SECONDS / 4.0)
	assert_between(room.awakening.brightness, 0.1, 0.6)


func test_windows_glow_brighter_as_the_hall_awakes() -> void:
	var room := _hall()
	var glass: ShaderMaterial = room.awakening.glowing()[0]
	room.awakening.fall_dark()
	var before: float = glass.get_shader_parameter("awake")
	room.awakening.follow(1.0)
	_settle(room)
	assert_gt(glass.get_shader_parameter("awake"), before)


func test_the_mist_stays_below_the_knee() -> void:
	for layer: MeshInstance3D in _hall().find_children("Mist*", "MeshInstance3D", true, false):
		assert_lt(layer.global_position.y, 0.6)


## Transparent things are drawn by their priority, so warnings always come out on top of the mist.
func test_no_mist_is_drawn_over_a_warning() -> void:
	for layer: MeshInstance3D in _hall().find_children("Mist*", "MeshInstance3D", true, false):
		assert_lt((layer.mesh as PlaneMesh).material.render_priority, 0)


## The camera looks over the near walls. Whatever stands outside must not rise into its view of the room.
func test_nothing_outside_hides_the_fight() -> void:
	for layout: StringName in [
		&"open_hall", &"frozen_yard", &"marble_court", &"long_gallery", &"broken_bridge",
		&"pendulum_yard", &"ring_terrace", &"throne_stairs", &"throne_terrace",
		&"crypt", &"crypt_hall",
	]:
		var room: Room = Run.LAYOUTS[layout].instantiate()
		add_child_autofree(room)
		_check_the_view(room)


func _check_the_view(room: Room) -> void:
	var nave := room.awakening.nave
	for mesh: MeshInstance3D in nave.find_children("*", "MeshInstance3D", true, false):
		assert_eq(mesh.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		for i in mesh.mesh.get_surface_count():
			for corner: Vector3 in mesh.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
				var place := mesh.global_transform * corner
				if _hides_the_fight(place, Rect2(-room.size / 2.0, room.size)):
					fail_test("%s stands in the way" % place)
					return
	pass_test("the view is free")


## Whether the camera sees this point in front of the floor or of somebody who stands there.
func _hides_the_fight(place: Vector3, floor_area: Rect2) -> bool:
	var steepness := tan(deg_to_rad(-IsoCamera.PITCH_DEGREES)) * sqrt(2.0)
	for height: float in [0.0, 1.0, 2.0]:
		var behind := (place.y - height) / steepness
		var is_in_front := behind > 0.0
		if is_in_front and floor_area.has_point(Vector2(place.x - behind, place.z - behind)):
			return true
	return false


func test_nothing_outside_can_be_touched() -> void:
	assert_eq(_hall().awakening.nave.find_children("*", "CollisionObject3D", true, false), [])


func test_a_run_begins_dark_and_the_knight_carries_light() -> void:
	Run._sword = Run.SWORDS[0]
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	var hall := _hall()
	run._room.queue_free()
	run._room = hall
	hall.awakening.fall_dark()
	run._show_light()
	assert_almost_eq(run._special_stage.room_light, hall.awakening.darkest, 0.001)
	assert_gt(run._player.lantern, 0.0)
	hall.awakening.follow(1.0)
	_settle(hall)
	run._show_light()
	assert_almost_eq(run._special_stage.room_light, 1.0, 0.001)
	assert_almost_eq(run._player.lantern, 0.0, 0.001)


func test_fires_burn_low_until_the_hall_awakes() -> void:
	var room := _hall()
	room.awakening.fall_dark()
	for fire in room.candles():
		assert_between(fire.strength, 0.4, 0.75, "the room is dark, but its fires still burn")
	room.awakening.follow(1.0)
	_settle(room)
	for fire in room.candles():
		assert_almost_eq(fire.strength, 1.0, 0.001)


func test_a_light_on_its_way_reserves_the_nearest_dark_candles() -> void:
	var room := _hall()
	room.awakening.fall_dark()
	room.awakening.follow(0.5)
	var goal := room.awakening.votives()[4]
	var chosen := room.awakening.call_light(goal.global_position)
	assert_eq(chosen, goal)
	assert_false(chosen.is_lit, "the light has not arrived yet")
	_settle(room)
	assert_false(chosen.is_lit, "and nobody else lights it")
	chosen.kindle()
	assert_eq(_lit(room), floori(room.awakening.votives().size() * 0.5))
	assert_ne(room.awakening.call_light(goal.global_position), null, "a light always has somewhere to go")


func test_a_light_that_earns_no_new_candle_flies_to_a_burning_one() -> void:
	var room := _hall()
	var chosen := room.awakening.call_light(Vector3.ZERO)
	assert_true(chosen.is_lit)


func test_a_special_hushes_every_other_light() -> void:
	var room := _hall()
	room.awakening.hush = 0.15
	for fire in room.candles():
		assert_almost_eq(fire.strength, 0.15, 0.001)
	assert_lt(room.awakening.glowing()[0].get_shader_parameter("awake"), 0.5)
	room.awakening.hush = 1.0
	assert_eq(room.candles()[0].strength, 1.0)


func test_a_combo_makes_the_windows_blaze() -> void:
	var room := _hall()
	var glass: ShaderMaterial = room.awakening.glowing()[0]
	var before: float = glass.get_shader_parameter("awake")
	room.awakening.blaze = 1.0
	assert_gt(glass.get_shader_parameter("awake"), before)


func test_the_end_of_a_fight_floods_the_hall_with_light_for_a_moment() -> void:
	var room := _hall()
	room.awakening.flood()
	assert_gt(room.awakening.light_share, 1.2)
	room.awakening._process(RoomAwakening.FLOOD_SECONDS + 0.1)
	assert_almost_eq(room.awakening.light_share, 1.0, 0.001)


func test_softer_flashes_soften_the_flood() -> void:
	var room := _hall()
	room.awakening.flood()
	var usual := room.awakening.light_share
	Preferences.settings.has_soft_flashes = true
	room.awakening.flood()
	Preferences.settings.has_soft_flashes = false
	assert_lt(room.awakening.light_share, usual)


func test_every_room_awakes(layout: StringName = use_parameters(Run.LAYOUTS.keys())) -> void:
	var room: Room = Run.LAYOUTS[layout].instantiate()
	add_child_autofree(room)
	assert_gte(room.awakening.votives().size(), 6)
	assert_eq(room.haze.sheets.size(), 2)
	room.awakening.fall_dark()
	assert_between(room.awakening.light_share, 0.2, 0.6)


func _run() -> Run:
	Run._sword = Run.SWORDS[0]
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	return run


func _enemy() -> Enemy:
	for i in 300:
		if not run._enemies.is_empty():
			break
		await wait_physics_frames(1)
	return run._enemies.values()[0]


func test_the_light_of_the_slain_flies_to_a_candle() -> void:
	_run()
	var enemy: Enemy = await _enemy()
	run._show_remains(enemy, Vector2.RIGHT, Color.WHITE)
	assert_eq(run.find_children("*", "SoulLight", true, false).size(), 1)


func test_a_blow_parts_the_mist() -> void:
	_run()
	assert_true(run._room.haze.is_whole)
	run._player.slash_requested.emit()
	assert_false(run._room.haze.is_whole)


func test_a_special_leaves_only_the_light_of_the_sword() -> void:
	_run()
	run._room.awakening.follow(1.0)
	_settle(run._room)
	run._special_stage.stage_light = 0.15
	run._show_light()
	assert_almost_eq(run._room.awakening.hush, 0.15, 0.001)
	assert_gt(run._player.lantern, 0.8)


func test_a_won_room_is_flooded_in_slow_motion() -> void:
	_run()
	run._celebrate_room()
	assert_lt(Engine.time_scale, 0.6)
	assert_gt(run._room.awakening.light_share, 1.0 * run._room.awakening.darkest)
	assert_eq(run.find_children("*", "LightFlood", true, false).size(), 1)


func test_a_light_on_its_way_leaves_with_its_room() -> void:
	_run()
	var enemy: Enemy = await _enemy()
	run._show_remains(enemy, Vector2.RIGHT, Color.WHITE)
	run._enemies.clear()
	run._enter_room()
	await wait_process_frames(2)
	assert_eq(run.find_children("*", "SoulLight", true, false).size(), 0)


func test_a_critical_blow_is_white_and_gold_and_lights_a_candle() -> void:
	run = load("res://game/run/run.tscn").instantiate()
	Run._sword = Run.SWORDS[0]
	run.fortune = ScriptedRandom.new([0])
	add_child_autofree(run)
	var enemy: Enemy = await _enemy()
	assert_eq(_lit(run._room), 0)
	enemy.global_position = run._player.global_position + Ground.to_world(run._player.aim) * 1.5
	run._player.slash_requested.emit()
	var beams := run.find_children("*", "BeamEffect", true, false)
	assert_true((beams[0] as BeamEffect).is_critical)
	assert_eq(_lit(run._room), 1)


func test_a_dash_opens_the_blind_spot() -> void:
	run = load("res://game/run/run.tscn").instantiate()
	Run._sword = Run.SWORDS[0]
	run.fortune = ScriptedRandom.new([99])
	add_child_autofree(run)
	run._session.inventory.add(ItemCatalog.find(ItemCatalog.BLIND_SPOT))
	run._player.dash_started.emit(Vector2.RIGHT)
	run._player.slash_requested.emit()
	var beams := run.find_children("*", "BeamEffect", true, false)
	assert_true((beams[0] as BeamEffect).is_critical)
