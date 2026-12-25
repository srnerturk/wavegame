extends GutTest
## The trial room of the sunken library: its water shows who is real, and its candles wait for a blow.

var run: Run


func after_each() -> void:
	Run._sword = null
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _open_room() -> Room:
	var room: Room = Run.LAYOUTS[&"reading_hall"].instantiate()
	add_child_autofree(room)
	return room


func _start() -> void:
	Run._sword = Run.SWORDS[0]
	Run._chapter = ChapterCatalog.SUNKEN_LIBRARY
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)


func _mirage(is_image: bool, distance := 6.0) -> Mirage:
	var prey := Node3D.new()
	add_child_autofree(prey)
	var enemy: Mirage = EnemySpawner.SCENES[EnemyCatalog.MIRAGE].instantiate()
	enemy.prey = prey
	enemy.position.x = distance
	add_child_autofree(enemy)
	if is_image:
		enemy.become_image()
	return enemy


func _skin(body: Node) -> MeshInstance3D:
	return body.find_children("*", "MeshInstance3D", true, false).filter(
		func(mesh: MeshInstance3D) -> bool: return mesh.get_surface_override_material_count() > 0)[0]


func _around(place: Vector3) -> Swing:
	return Swing.single(BurstBeam.new(1.0, 10, false), Ground.to_plane(place), Vector2.RIGHT)


func test_water_mirrors_bodies_only_where_there_is_water() -> void:
	var enemy := _mirage(false)
	assert_null(_skin(enemy.get_node("Body")).get_surface_override_material(0).next_pass)
	var room: Room = Run.LAYOUTS[&"reading_hall"].instantiate()
	add_child(room)
	assert_not_null(_skin(enemy.get_node("Body")).get_surface_override_material(0).next_pass)
	room.free()
	assert_null(_skin(enemy.get_node("Body")).get_surface_override_material(0).next_pass)


func test_the_next_room_keeps_its_water_when_the_last_one_goes() -> void:
	var last: Room = Run.LAYOUTS[&"reading_hall"].instantiate()
	add_child(last)
	_open_room()
	last.free()
	assert_not_null(ToonLook.mirror)


func test_an_image_has_no_reflection() -> void:
	assert_eq(_skin(_mirage(true).get_node("Body")).get_instance_shader_parameter("reflected"), 0.0)
	assert_ne(_skin(_mirage(false).get_node("Body")).get_instance_shader_parameter("reflected"), 0.0)


## Where the real one stands does not matter here, only that it has split already.
func test_only_the_real_one_warns_and_strikes() -> void:
	for is_image: bool in [true, false]:
		var enemy := _mirage(is_image, 3.0)
		watch_signals(enemy)
		await wait_until(func() -> bool: return get_signal_emit_count(enemy, "struck_prey") > 0, 6.0)
		var blows := 0 if is_image else 1
		assert_signal_emit_count(enemy, "attack_started", blows)
		assert_signal_emit_count(enemy, "struck_prey", blows)


## Nobody else comes, or the crowd would slay the knight while the test waits.
func _start_with_a_mirage() -> void:
	_start()
	run._session._waves = WaveDirector.new([[EnemyCatalog.MIRAGE]])


func _split_in_run() -> Array[Mirage]:
	_start_with_a_mirage()
	assert_true(await wait_until(func() -> bool: return _mirages().size() == 3, 12.0), "it splits by itself")
	return _mirages()


func _mirages() -> Array[Mirage]:
	var all: Array[Mirage] = []
	all.assign(run._enemies.values().filter(func(one: Enemy) -> bool: return one is Mirage))
	return all


func _real_one() -> Mirage:
	return _mirages().filter(func(one: Mirage) -> bool: return not one.is_image)[0]


func _strike(enemy: Mirage, damage := 1) -> void:
	run._release(
		Swing.single(BurstBeam.new(0.1, damage, false), Ground.to_plane(enemy.global_position), Vector2.RIGHT), 0)


func test_it_splits_into_three_of_the_same_size_that_all_rise_at_once() -> void:
	var all: Array[Mirage] = await _split_in_run()
	assert_eq(all.filter(func(one: Mirage) -> bool: return one.is_image).size(), 2)
	for one in all:
		assert_lt(one._emerging_seconds, Enemy.EMERGE_SECONDS)
		assert_eq(one._size, 1.0)


func test_a_blow_on_the_real_one_staggers_it() -> void:
	await _split_in_run()
	_strike(_real_one())
	assert_eq(_mirages().size(), 1)
	assert_true(_real_one().is_staggered)
	assert_true(await wait_until(func() -> bool: return not _real_one().is_staggered, Mirage.STAGGER_SECONDS + 1.0))


func test_a_blow_on_an_image_makes_all_three_real() -> void:
	var all: Array[Mirage] = await _split_in_run()
	_strike(all.filter(func(one: Mirage) -> bool: return one.is_image)[0])
	assert_eq(_mirages().size(), 3)
	for one in _mirages():
		assert_false(one.is_image)
		assert_ne(_skin(one.get_node("Body")).get_instance_shader_parameter("reflected"), 0.0)
	assert_eq(run._hud._notice.text, "IMAGES_AWAKE")


func test_candle_light_shows_that_an_image_is_hollow() -> void:
	await _split_in_run()
	var stand := run._room.candelabra()[0]
	for one in _mirages():
		one.process_mode = Node.PROCESS_MODE_DISABLED
		one.global_position = stand.global_position + Vector3.RIGHT
	await wait_process_frames(2)
	assert_false(_mirages().any(func(one: Mirage) -> bool: return one.is_seen_through), "it is dark")
	run._release(_around(stand.global_position + Vector3.LEFT), 0)
	await wait_process_frames(2)
	assert_eq(_mirages().size(), 3)
	for one in _mirages():
		assert_eq(one.is_seen_through, one.is_image)
		assert_eq(_skin(one.get_node("Body")).material_override != null, one.is_image)
		one.global_position = stand.global_position + Vector3.RIGHT * (DarkCandles.LIGHT_RADIUS + 1.0)
	await wait_process_frames(2)
	assert_false(_mirages().any(func(one: Mirage) -> bool: return one.is_seen_through))


func test_the_first_split_of_a_run_is_explained() -> void:
	await _split_in_run()
	assert_eq(run._hud._notice.text, "CANDLES_SHOW_IMAGES")


func test_a_blow_lights_the_candles_it_touches() -> void:
	var room := _open_room()
	var stands := room.candelabra()
	assert_eq(stands.size(), 6)
	room.awakening.fall_dark()
	assert_false(stands.any(func(one: VotiveCandles) -> bool: return one.is_lit))
	assert_eq(room.light_candles(_around(stands[2].global_position)), [stands[2]] as Array[VotiveCandles])
	assert_true(stands[2].is_lit)
	assert_false(stands[3].is_lit)
	assert_eq(room.light_candles(_around(stands[2].global_position)), [] as Array[VotiveCandles])


func test_the_knights_own_blow_lights_them() -> void:
	_start()
	var stand := run._room.candelabra()[0]
	assert_false(stand.is_lit)
	run._release(_around(stand.global_position), 0)
	assert_true(stand.is_lit)


## Until then the water is needed: it tells who is real.
func test_the_water_drains_only_when_the_room_is_won() -> void:
	var room := _open_room()
	var water: ShallowWater = room.find_children("*", "ShallowWater", true, false)[0]
	room.awakening.fall_dark()
	room.awakening.follow(1.0)
	await wait_physics_frames(5)
	assert_eq(water.level, 1.0)
	room.celebrate()
	assert_true(await wait_until(func() -> bool: return water.level == 0.0, ShallowWater.DRAIN_SECONDS + 1.0))
	assert_true(room.candelabra().all(func(one: VotiveCandles) -> bool: return one.is_lit))


func test_warnings_lie_above_the_water() -> void:
	var water: ShallowWater = _open_room().find_children("*", "ShallowWater", true, false)[0]
	assert_lt(water.global_position.y, DangerMark.HEIGHT)
	assert_lt((water.mesh as PlaneMesh).material.render_priority, 0)
	assert_lt(ToonLook.mirror.render_priority, (water.mesh as PlaneMesh).material.render_priority)


func test_images_fade_with_the_real_one() -> void:
	await _split_in_run()
	_strike(_real_one(), 1000)
	assert_eq(_mirages(), [] as Array[Mirage])


func test_the_boss_of_the_trial_comes_without_a_story() -> void:
	_start()
	BossTrial.begin(run)
	assert_true(run._session.is_boss_fight)
	assert_true(await wait_until(func() -> bool: return run._boss != null, 6.0))
