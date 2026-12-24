extends GutTest
## The last step of a run: one giant with its own rules.

const State := RunSession.State
const BOSS_ID := 1
const PLACE := Vector2(1, 0)

var run: RunSession


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	run.skip_to_boss()


func _enter_boss() -> void:
	for kind in run.tick(0.15):
		run.add_enemy(BOSS_ID, kind)
	run.tick(BossStages.CHANGE_SECONDS)


func _strike_boss(damage: int) -> StrikeReport:
	return run.strike(
		Swing.single(ArcBeam.new(4.0, 120.0, damage, false), Vector2.ZERO, Vector2.RIGHT),
		[ArenaSession.Target.new(BOSS_ID, PLACE, 1.0)]
	)


func _slay_guards(first_id: int, count: int) -> void:
	for id in range(first_id, first_id + count):
		run.add_enemy(id, EnemyCatalog.RUNNER)
		run.bomber_struck([id])


func test_the_boss_comes_out_alone() -> void:
	assert_true(run.is_boss_fight)
	assert_null(run.fight.boss, "not here yet")
	assert_eq(run.tick(0.15), [EnemyCatalog.EMBER_GOLEM] as Array[StringName])
	run.add_enemy(BOSS_ID, EnemyCatalog.EMBER_GOLEM)
	assert_eq(run.tick(30.0), [] as Array[StringName])
	assert_eq(run.fight.boss.health_ratio, 1.0)


func test_a_swing_before_the_boss_is_here_changes_nothing() -> void:
	assert_eq(_strike_boss(10).hits.size(), 0)
	assert_eq(run.state, State.FIGHTING)


func test_a_changing_boss_takes_no_harm_from_anything() -> void:
	run.inventory.add(ItemCatalog.find(ItemCatalog.ICE_CORE))
	run.add_enemy(BOSS_ID, EnemyCatalog.EMBER_GOLEM)
	var hit := _strike_boss(100).hits[0]
	assert_true(hit.blocked)
	assert_eq(hit.slow_seconds, 0.0)
	assert_true(run.hazard_struck([BOSS_ID]).hits[0].blocked)
	assert_eq(run.fight.boss.health_ratio, 1.0)


func test_losing_health_brings_the_next_stage() -> void:
	_enter_boss()
	assert_eq(_strike_boss(360).hits[0].damage, 360)
	assert_almost_eq(run.fight.boss.health_ratio, 0.6, 0.001)
	assert_eq(run.fight.boss.stages.current, 2)
	assert_true(_strike_boss(10).hits[0].blocked)
	run.tick(BossStages.CHANGE_SECONDS)
	assert_false(_strike_boss(10).hits[0].blocked)


func test_the_combo_does_not_multiply_its_points() -> void:
	_enter_boss()
	_slay_guards(10, 10)
	assert_eq(run.fight.multiplier, 3)
	assert_eq(_strike_boss(900).points_awarded, 5000)


func test_slaying_the_boss_wins_even_among_its_guards() -> void:
	_enter_boss()
	run.add_enemy(2, EnemyCatalog.RUNNER)
	_strike_boss(900)
	assert_eq(run.state, State.ENDED)
	assert_true(run.did_win)
	assert_eq(run.fight.boss.health_ratio, 0.0)


func test_slaying_its_guards_wins_nothing() -> void:
	_enter_boss()
	_slay_guards(10, 20)
	assert_eq(run.state, State.FIGHTING)


func test_guards_come_in_sixes_but_never_more_than_ten() -> void:
	_enter_boss()
	var guards := run.call_guards()
	assert_eq(guards.size(), 6)
	assert_eq(guards[0], EnemyCatalog.RUNNER)
	for id in range(10, 16):
		run.add_enemy(id, EnemyCatalog.RUNNER)
	assert_eq(run.call_guards().size(), 4)
	for id in range(16, 20):
		run.add_enemy(id, EnemyCatalog.RUNNER)
	assert_eq(run.call_guards().size(), 0)


func test_a_heavy_blow_takes_two_hearts_and_a_seal_stops_all_of_it() -> void:
	run.hearts.raise_shield()
	assert_eq(run.player_was_hit(true), Hearts.Outcome.BLOCKED)
	assert_eq(run.hearts.current, 5)
	assert_eq(run.player_was_hit(true), Hearts.Outcome.HURT)
	assert_eq(run.hearts.current, 3)
	run.player_was_hit(true)
	assert_eq(run.player_was_hit(true), Hearts.Outcome.DIED)
	assert_eq(run.hearts.current, 0)
	assert_false(run.did_win)


func test_the_boss_never_joins_an_ordinary_room() -> void:
	for room in range(1, 9):
		for kind in ChapterCatalog.first().specials_known_in(room):
			assert_false(kind.is_boss)
