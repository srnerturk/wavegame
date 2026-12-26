extends GutTest
## The six items that the levels of the chapters open.

var run: RunSession


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	watch_signals(run)


func _own(id: StringName) -> void:
	run.inventory.add(ItemCatalog.find(id))


func _strike(damage: int, kind := EnemyCatalog.SHIELDBEARER) -> StrikeReport:
	run.add_enemy(1, kind)
	return run.strike(
		Swing.special(ArcBeam.new(4.0, 120.0, damage, false), Vector2.ZERO, Vector2.RIGHT),
		[ArenaSession.Target.new(1, Vector2(1, 0), 0.4)])


## Strong ones hold on the first time.
func _throw_down(kind: StringName) -> void:
	run.add_enemy(1, kind)
	for i in 2:
		run.fell(1)


func _throw() -> SecondStrike:
	return run.try_second_move(Vector2.ZERO, Vector2.RIGHT)


func test_a_quill_brings_the_second_move_back_sooner() -> void:
	_own(ItemCatalog.SCRIBE_QUILL)
	_throw()
	var seconds := run.second_move.cooldown_seconds
	run.tick(seconds * 0.6)
	assert_null(_throw())
	run.tick(seconds * 0.06)
	assert_not_null(_throw())


func test_a_slain_elite_fills_the_special_of_whoever_has_the_cracked_crown() -> void:
	_throw_down(EnemyCatalog.ELITE_RUNNER)
	var usual := run.special_ratio
	before_each()
	_own(ItemCatalog.CRACKED_CROWN)
	_throw_down(EnemyCatalog.ELITE_RUNNER)
	assert_almost_eq(run.special_ratio - usual, 0.15, 0.001)
	assert_signal_emitted_with_parameters(run, "power_worked", [ItemCatalog.CRACKED_CROWN])
	var before := run.special_ratio
	_throw_down(EnemyCatalog.RUNNER)
	assert_lt(run.special_ratio - before, 0.15)


func test_a_golem_heart_is_one_more_heart() -> void:
	var hearts := run.hearts.maximum
	run.player_was_hit()
	_own(ItemCatalog.GOLEM_HEART)
	assert_eq(run.hearts.maximum, hearts + 1)
	assert_eq(run.hearts.current, hearts, "it comes full")


func test_a_wolf_fang_sharpens_three_blows_after_a_perfect_dodge() -> void:
	_own(ItemCatalog.WOLF_FANG)
	assert_eq(_strike(10).hits[0].damage, 10)
	run.dodge_perfectly()
	var damages: Array[int] = []
	for i in 4:
		damages.append(_strike(10).hits[0].damage)
	assert_eq(damages, [30, 15, 15, 10] as Array[int], "the counter blow is among them")


func test_every_third_second_move_costs_nothing_with_a_twin_shadow() -> void:
	_own(ItemCatalog.TWIN_SHADOW)
	for i in 2:
		assert_not_null(_throw())
		assert_null(_throw())
		run.tick(run.second_move.cooldown_seconds)
	assert_not_null(_throw())
	assert_signal_emitted_with_parameters(run, "power_worked", [ItemCatalog.TWIN_SHADOW])
	assert_not_null(_throw(), "the third one was free")
	assert_null(_throw())


func test_the_kings_seal_makes_the_shop_cheaper() -> void:
	var usual := run.item_price_factor
	_own(ItemCatalog.KINGS_SEAL)
	assert_almost_eq(run.item_price_factor, usual * 0.8, 0.001)
