extends GutTest
## A run through the library: the tricks of its enemies and its boss, wired together.

var run: Run


func after_each() -> void:
	Run._sword = null
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


## Only these come, and the knight cannot be slain while the test waits.
func _start(kinds: Array = []) -> void:
	Run._sword = Run.SWORDS[0]
	Run._chapter = ChapterCatalog.SUNKEN_LIBRARY
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	run._player.is_protected = true
	run._session._waves = WaveDirector.new([kinds])


func _first(kind: Variant) -> Enemy:
	for enemy: Enemy in run._enemies.values():
		if is_instance_of(enemy, kind):
			return enemy
	return null


func _until_there(kind: Variant) -> Enemy:
	await wait_until(func() -> bool: return _first(kind) != null, 4.0)
	return _first(kind)


func _start_boss() -> ShadowSage:
	_start()
	BossTrial.begin(run)
	run._player.is_protected = true
	run._session.inventory._items.clear()
	await wait_until(func() -> bool: return run._boss != null, 6.0)
	return run._boss as ShadowSage


func _strike_at(place: Vector3) -> void:
	run._release(Swing.single(BurstBeam.new(0.5, 1), Ground.to_plane(place), Vector2.RIGHT), 0)


func test_a_scribe_learns_the_blow_of_the_knight() -> void:
	_start([EnemyCatalog.SCRIBE])
	var scribe: Scribe = await _until_there(Scribe)
	assert_eq(scribe._written, [] as Array[Beam])
	run._on_slash_requested()
	assert_eq(scribe._written.size(), 1)
	assert_eq(scribe.get_node("Sign").get_child_count(), 1)
	assert_eq(run._hud._notice.text, "SCRIBE_WRITES")


func test_the_librarian_hears_a_dash_and_the_end_of_a_series() -> void:
	_start([EnemyCatalog.BLIND_LIBRARIAN])
	var librarian: BlindLibrarian = await _until_there(BlindLibrarian)
	_strike_at(Vector3.ZERO)
	assert_eq(librarian._heard, BlindLibrarian.NOWHERE)
	run._on_dash_started(Vector2.RIGHT)
	assert_eq(librarian._heard, Ground.to_plane(run._player.global_position))
	librarian._heard = BlindLibrarian.NOWHERE
	run._release(Swing.single(BurstBeam.new(0.5, 1, true), Vector2.ZERO, Vector2.RIGHT), 0)
	assert_ne(librarian._heard, BlindLibrarian.NOWHERE)


func test_the_librarian_harms_the_others() -> void:
	_start([EnemyCatalog.BLIND_LIBRARIAN, EnemyCatalog.PAGE_CREATURE])
	var librarian: BlindLibrarian = await _until_there(BlindLibrarian)
	await wait_until(func() -> bool: return run._enemies.size() == 2, 2.0)
	var creature: Enemy = run._enemies.values().filter(
		func(enemy: Enemy) -> bool: return enemy != librarian)[0]
	librarian.ground_struck.emit(Ground.to_plane(creature.global_position), 1.0)
	assert_eq(run._enemies.size(), 1)


func test_a_mimic_lies_where_a_chest_would() -> void:
	_start([EnemyCatalog.MIMIC])
	var mimic: Mimic = await _until_there(Mimic)
	assert_lt(Ground.to_plane(mimic.global_position - run._room.chest_place()).length(), 0.1)


func test_the_sage_drinks_the_light_and_the_knight_takes_it_back() -> void:
	var sage: ShadowSage = await _start_boss()
	sage.light_drawn.emit()
	run._session.fight.tick(SwallowedLight.DRAWING_SECONDS, false)
	run._show_swallowed_light()
	assert_false(run._room.candelabra().any(func(one: VotiveCandles) -> bool: return one.is_lit))
	assert_true(run._session.fight.boss.is_untouchable)
	for stand in run._room.candelabra():
		_strike_at(stand.global_position)
		assert_true(stand.is_lit)
	run._session.fight.tick(0.1, false)
	assert_false(run._session.fight.boss.is_untouchable)


func test_shadows_put_the_candles_out() -> void:
	var sage: ShadowSage = await _start_boss()
	sage.light_drawn.emit()
	sage.snuffers_called.emit()
	var snuffer := _first(Snuffer) as Snuffer
	var stand := run._room.candelabra()[0]
	snuffer.candle_snuffed.emit(stand)
	run._show_swallowed_light()
	assert_false(stand.is_lit)


func test_a_false_candle_stands_among_the_real_ones_until_it_is_struck() -> void:
	var sage: ShadowSage = await _start_boss()
	sage.light_drawn.emit()
	run._session.fight.tick(SwallowedLight.DRAWING_SECONDS, false)
	sage.false_candle_set.emit()
	assert_not_null(run._false_candle)
	_strike_at(run._false_candle.global_position)
	run._show_swallowed_light()
	assert_null(run._false_candle)


func test_striking_a_false_sage_makes_all_three_real() -> void:
	var sage: ShadowSage = await _start_boss()
	run._session.fight.tick(BossStages.CHANGE_SECONDS, false)
	var places: Array[Vector3] = [Vector3(3.0, 0.0, 0.0), Vector3(-3.0, 0.0, 0.0)]
	sage.split.emit(places)
	assert_eq(run._enemies.size(), 3)
	var image := _first(Mirage)
	_strike_at(image.global_position)
	assert_false(image.is_image)
	assert_eq(run._enemies.size(), 3)


func test_he_takes_the_shape_of_the_knight_in_a_dark_room() -> void:
	var sage: ShadowSage = await _start_boss()
	sage.shape_taken.emit()
	assert_eq(sage.sword, Run._sword)
	run._show_swallowed_light()
	assert_false(run._room.candelabra().any(func(one: VotiveCandles) -> bool: return one.is_lit))
	run._session.fight.tick(BossStages.CHANGE_SECONDS, false)
	run._release(Swing.single(
		BurstBeam.new(1.0, 99999), Ground.to_plane(sage.global_position), Vector2.RIGHT), 0)
	assert_true(run._session.did_win)
