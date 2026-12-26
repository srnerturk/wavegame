extends GutTest
## The enemies of the sunken library: each has a trick, and each trick can be seen through.

var prey: Node3D


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func _enter(kind: StringName, distance: float) -> Enemy:
	var enemy: Enemy = EnemySpawner.SCENES[EnemyCatalog.find(kind).body].instantiate()
	enemy.prey = prey
	enemy.position.x = distance
	add_child_autofree(enemy)
	watch_signals(enemy)
	return enemy


func _until_struck(enemy: Enemy, signal_name := "struck_prey") -> bool:
	return await wait_until(func() -> bool: return get_signal_emit_count(enemy, signal_name) > 0, 5.0)


func test_a_scribe_that_has_seen_nothing_does_not_strike() -> void:
	var scribe: Scribe = _enter(EnemyCatalog.SCRIBE, 3.0)
	await wait_seconds(2.0)
	assert_signal_not_emitted(scribe, "attack_started")


func test_a_scribe_gives_back_the_shape_it_saw() -> void:
	for blow: Beam in [ArcBeam.new(4.0, 120.0, 10), LineBeam.new(9.0, 1.0, 10), BurstBeam.new(3.2, 10)]:
		var scribe: Scribe = _enter(EnemyCatalog.SCRIBE, 3.0)
		scribe.learn([blow])
		assert_true(await wait_until(func() -> bool: return scribe.get_node("Mark").visible, 4.0), "it warns")
		assert_signal_not_emitted(scribe, "struck_prey")
		assert_true(await _until_struck(scribe))
		var placed: PlacedBeam = get_signal_parameters(scribe, "blow_struck")[0]
		assert_same(placed.beam, blow)
		scribe.queue_free()


func test_its_blow_misses_whoever_leaves_the_mark() -> void:
	var scribe: Scribe = _enter(EnemyCatalog.SCRIBE, 3.0)
	scribe.learn([LineBeam.new(9.0, 1.0, 10)])
	await wait_until(func() -> bool: return scribe.get_node("Mark").visible, 4.0)
	prey.position.z = 3.0
	await _until_struck(scribe, "blow_struck")
	assert_signal_not_emitted(scribe, "struck_prey")


func test_an_elite_scribe_strikes_twice() -> void:
	var scribe: Scribe = _enter(EnemyCatalog.SCRIBE, 2.0)
	scribe.learn([BurstBeam.new(3.2, 10), ArcBeam.new(4.0, 120.0, 10)])
	assert_true(await wait_until(
		func() -> bool: return get_signal_emit_count(scribe, "blow_struck") == 2, 6.0))
	assert_signal_emit_count(scribe, "attack_started", 1)


func test_the_librarian_does_not_notice_whoever_is_quiet() -> void:
	var librarian: BlindLibrarian = _enter(EnemyCatalog.BLIND_LIBRARIAN, 2.0)
	await wait_seconds(3.0)
	assert_signal_not_emitted(librarian, "attack_started")


func test_the_librarian_strikes_where_it_heard_something() -> void:
	var librarian: BlindLibrarian = _enter(EnemyCatalog.BLIND_LIBRARIAN, 4.0)
	await wait_seconds(Enemy.EMERGE_SECONDS + 0.1)
	librarian.hear(Vector2.ZERO)
	assert_true(await _until_struck(librarian, "ground_struck"))
	assert_signal_emit_count(librarian, "prey_crushed", 1)
	var struck: Array = get_signal_parameters(librarian, "ground_struck")
	assert_lt((struck[0] as Vector2).length(), 0.1)


func test_who_leaves_the_place_of_the_noise_is_safe() -> void:
	var librarian: BlindLibrarian = _enter(EnemyCatalog.BLIND_LIBRARIAN, 4.0)
	await wait_seconds(Enemy.EMERGE_SECONDS + 0.1)
	librarian.hear(Vector2.ZERO)
	prey.position.z = 5.0
	await _until_struck(librarian, "ground_struck")
	assert_signal_not_emitted(librarian, "prey_crushed")


func test_the_blow_of_an_elite_spreads_in_a_second_wave() -> void:
	var librarian: BlindLibrarian = _enter(EnemyCatalog.BLIND_LIBRARIAN, 2.0)
	librarian.make_elite()
	await wait_seconds(Enemy.EMERGE_SECONDS + 0.1)
	librarian.hear(Vector2.ZERO)
	prey.position.z = 3.4
	assert_true(await _until_struck(librarian, "prey_crushed"), "the wave gets farther than the blow")
	assert_signal_emit_count(librarian, "ground_struck", 2)


func test_a_mimic_waits_until_somebody_comes_close() -> void:
	var mimic: Mimic = _enter(EnemyCatalog.MIMIC, 6.0)
	await wait_seconds(1.5)
	assert_almost_eq(mimic.global_position.x, 6.0, 0.01)
	assert_true(mimic.is_asleep)
	prey.position.x = 5.0
	await wait_physics_frames(3)
	assert_false(mimic.is_asleep)
	assert_true(await _until_struck(mimic))


func test_a_blow_wakes_a_mimic() -> void:
	var mimic: Mimic = _enter(EnemyCatalog.MIMIC, 9.0)
	mimic.knock_back(Vector2.RIGHT)
	assert_false(mimic.is_asleep)


func test_a_sleeping_mimic_breathes() -> void:
	var mimic: Mimic = _enter(EnemyCatalog.MIMIC, 9.0)
	assert_true(await wait_until(func() -> bool: return (mimic.get_node("Body") as CharacterModel).is_playing(&"breathe"), Mimic.BREATH_PAUSE + 1.0))


func test_a_snuffer_puts_out_the_nearest_burning_candle() -> void:
	var stands: Array[VotiveCandles] = []
	for x: float in [2.0, 4.0]:
		var stand: VotiveCandles = load("res://game/rooms/candelabrum.tscn").instantiate()
		stand.position.x = x
		add_child_autofree(stand)
		stands.append(stand)
	stands[0].snuff()
	var snuffer: Snuffer = _enter(EnemyCatalog.SNUFFER, 0.0)
	snuffer.stands = stands
	assert_true(await _until_struck(snuffer, "candle_snuffed"))
	assert_signal_emitted_with_parameters(snuffer, "candle_snuffed", [stands[1]])


## Between two bookcases there is no room for a ring.
func test_a_mirage_splits_in_a_narrow_aisle_too() -> void:
	for side: float in [-1.0, 1.0]:
		var wall := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		(shape.shape as BoxShape3D).size = Vector3(12.0, 2.0, 0.4)
		wall.add_child(shape)
		wall.position = Vector3(4.0, 1.0, side * 1.0)
		add_child_autofree(wall)
	var mirage := _enter(EnemyCatalog.MIRAGE, 4.0)
	assert_true(await _until_struck(mirage, "split"))
	var places: Array = get_signal_parameters(mirage, "split")[0]
	assert_eq(places.size(), 2)
	assert_gt((places[0] as Vector3).distance_to(places[1]), 0.8)
	assert_lt(absf((places[0] as Vector3).z), 0.5)


## All stand on one side of the prey, close together.
func _enter_split_mirages() -> Array[Mirage]:
	var mirages: Array[Mirage] = []
	for i in 3:
		var one: Mirage = _enter(EnemyCatalog.MIRAGE, 3.0)
		one.global_position += Vector3(0.0, 0.0, i - 1.0)
		if i == 0:
			one._enter(Mirage.State.CIRCLING)
		else:
			one.become_image()
		mirages.append(one)
	return mirages


func test_a_split_mirage_stands_far_from_its_images() -> void:
	var mirage := _enter(EnemyCatalog.MIRAGE, 4.0)
	assert_true(await _until_struck(mirage, "split"))
	var places: Array = get_signal_parameters(mirage, "split")[0]
	for place: Vector3 in places:
		assert_gt(place.distance_to(mirage.global_position), 4.0)


func test_they_spread_out_around_their_prey() -> void:
	var mirages := _enter_split_mirages()
	for one in mirages:
		one._patience = INF
	await wait_seconds(3.0)
	for one in mirages:
		for other in mirages:
			if one != other:
				var gap := absf(one._offset_to_prey().angle_to(other._offset_to_prey()))
				assert_gt(rad_to_deg(gap), 90.0)


func test_they_dart_in_one_at_a_time_while_images_are_among_them() -> void:
	var mirages := _enter_split_mirages()
	var most := 0
	for frame in 300:
		await wait_physics_frames(1)
		most = maxi(most, mirages.filter(func(one: Mirage) -> bool: return one.is_striking_out).size())
	assert_eq(most, 1)


func test_they_no_longer_wait_for_each_other_once_all_are_real() -> void:
	var mirages := _enter_split_mirages()
	for one in mirages:
		if one.is_image:
			one.awaken()
		one._patience = 0.0
	await wait_seconds(Enemy.EMERGE_SECONDS + 0.1)
	assert_true(mirages.all(func(one: Mirage) -> bool: return one.is_striking_out))
