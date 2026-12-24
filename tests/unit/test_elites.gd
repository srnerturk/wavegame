extends GutTest
## Now and then one enemy of a late room is stronger, and pays for it.

const ELITES: Array[StringName] = [
	EnemyCatalog.ELITE_RUNNER, EnemyCatalog.ELITE_ARCHER, EnemyCatalog.ELITE_SHIELDBEARER
]


func _count_elites(room: int, run_seed: int) -> int:
	var count := 0
	for wave in WavePlanner.plan(ChapterCatalog.first().budgets[room - 1], 3, room, EngineRandomSource.new(run_seed)):
		for id: StringName in wave:
			count += int(id in ELITES)
	return count


func test_they_only_come_after_the_fifth_room_and_not_always() -> void:
	var early := 0
	var late: Array[int] = []
	for run_seed in 60:
		for room in [1, 3, 5]:
			early += _count_elites(room, run_seed)
		late.append(_count_elites(7, run_seed))
	assert_eq(early, 0)
	assert_true(late.has(0), "a room without one")
	assert_between(late.reduce(func(a: int, b: int) -> int: return a + b), 30, 90)
	assert_lte(late.max(), 3)


func test_an_elite_has_the_body_of_another_but_lives_and_pays_more(
	params: Array = use_parameters([
		[EnemyCatalog.ELITE_RUNNER, EnemyCatalog.RUNNER],
		[EnemyCatalog.ELITE_ARCHER, EnemyCatalog.ARCHER],
		[EnemyCatalog.ELITE_SHIELDBEARER, EnemyCatalog.SHIELDBEARER],
	])
) -> void:
	var elite := EnemyCatalog.find(params[0])
	var base := EnemyCatalog.find(params[1])
	assert_true(elite.is_elite)
	assert_eq(elite.body, base.id)
	assert_eq(base.body, base.id)
	assert_eq(elite.has_shield, base.has_shield)
	assert_gte(elite.health, base.health * 3)
	assert_eq(elite.points, base.points * 3)
	assert_eq(elite.gold, base.gold * 4)
	assert_eq(elite.max_alive, 1)


func test_its_gold_is_more_than_its_points_tell() -> void:
	var run := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	run.add_enemy(1, EnemyCatalog.ELITE_RUNNER)
	run.strike(
		Swing.single(ArcBeam.new(4.0, 120.0, 500, false), Vector2.ZERO, Vector2.RIGHT),
		[ArenaSession.Target.new(1, Vector2(1, 0), 0.4)])
	assert_eq(run.total_score, 90)
	assert_eq(run.wallet.balance, roundi(120 * Combo.MIN_GOLD_FACTOR))
