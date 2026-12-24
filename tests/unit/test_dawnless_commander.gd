extends GutTest
## The boss of the ramparts falls once, stands as a statue, and gets up for a last fight.

const COMMANDER := EnemyCatalog.DAWNLESS_COMMANDER

var fight: ArenaSession


func before_each() -> void:
	fight = ArenaSession.new(TestSwords.dawn(), Inventory.new(), FakeWalls.none())
	fight.add_enemy(1, EnemyCatalog.find(COMMANDER))
	fight.tick(BossStages.CHANGE_SECONDS, false)


func _hit(damage: int, source := StrikeReport.Source.BEAM) -> StrikeReport.Hit:
	return fight.damage_enemies([1], damage, source).hits[0]


func test_he_wakes_his_soldiers_when_half_his_health_is_gone() -> void:
	_hit(fight.boss.kind.health / 2)
	assert_eq(fight.boss.stages.current, 2)


func test_however_hard_the_blow_he_rises_once(source: int = use_parameters(
	[StrikeReport.Source.BEAM, StrikeReport.Source.BURN]
)) -> void:
	var fall := _hit(100_000, source)
	assert_false(fall.died)
	assert_true(fall.became_statue)
	assert_eq(fight.boss.stages.current, 3)
	assert_almost_eq(fight.boss.health_ratio, ArenaSession.RISEN_BOSS_HEALTH, 0.01)


func test_nothing_harms_him_until_he_stands_again() -> void:
	fight.cast(Spell.find(Spell.FLAME_WAVE), Vector2.ZERO, Vector2.RIGHT,
		[ArenaSession.Target.new(1, Vector2(1, 0), 0.6)])
	_hit(100_000)
	assert_null(fight.boss.burn, "the ice puts the fire out")
	fight.tick(BossStages.RISE_SECONDS - 0.1, false)
	assert_true(_hit(10).blocked)
	fight.tick(0.1, false)
	assert_false(_hit(10).blocked)


func test_the_second_fall_is_the_last() -> void:
	_hit(100_000)
	fight.tick(BossStages.RISE_SECONDS, false)
	var end := _hit(100_000)
	assert_true(end.died)
	assert_eq(fight.boss.health_ratio, 0.0)


func test_no_bell_wakes_him_early() -> void:
	_hit(100_000)
	assert_eq(fight.wake_statues(), [] as Array[int])


func test_he_waits_at_the_end_of_the_ramparts_and_calls_his_own() -> void:
	var ramparts := ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS)
	assert_eq(ramparts.boss, COMMANDER)
	var run := RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(), ramparts)
	run.skip_to_boss()
	assert_eq(run.tick(0.15), [COMMANDER] as Array[StringName])
	assert_eq(run.call_guards()[0], EnemyCatalog.FROZEN_SOLDIER)
