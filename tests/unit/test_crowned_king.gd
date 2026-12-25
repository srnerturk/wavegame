extends GutTest
## The king's shield of light, the moments he is open, and the light that flows back into the knight.

const KING := 1
const GUARD := 2
const HERE := Vector2(3.0, 0.0)

var run: RunSession


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	run.add_enemy(KING, EnemyCatalog.CROWNED_KING)
	run.tick(BossStages.CHANGE_SECONDS)


func _strike(damage: int) -> StrikeReport.Hit:
	return run.strike(
		Swing.single(BurstBeam.new(6.0, damage), Vector2.ZERO, Vector2.RIGHT),
		[ArenaSession.Target.new(KING, HERE, 0.5)]).hits[0]


func _weaken_to(share: float) -> void:
	run.fight.boss.health = roundi(run.fight.boss.most_health * share) + 1
	_strike(5)
	run.tick(BossStages.CHANGE_SECONDS)


func test_on_his_throne_he_has_no_shield() -> void:
	assert_null(run.fight.boss.light_shield)
	assert_false(_strike(10).blocked)


func test_on_foot_a_shield_of_light_takes_the_blows() -> void:
	_weaken_to(0.65)
	assert_eq(run.fight.boss.stages.current, 2)
	var health := run.fight.boss.health
	for i in LightShield.BLOWS:
		assert_true(_strike(10).blocked, str(i))
	assert_eq(run.fight.boss.health, health)
	assert_false(run.fight.boss.light_shield.is_up)
	assert_false(_strike(10).blocked)


func test_fire_neither_harms_him_through_it_nor_wears_it_down() -> void:
	_weaken_to(0.65)
	for i in LightShield.BLOWS * 2:
		run.fight.damage_enemies([KING], 5, StrikeReport.Source.BURN)
	assert_true(run.fight.boss.light_shield.is_up)


func test_a_guard_hurled_at_him_breaks_it_at_once() -> void:
	_weaken_to(0.65)
	run.hurl_guard(Vector2.ZERO, Vector2.UP, HERE)
	assert_true(run.fight.boss.light_shield.is_up, "past him")
	run.hurl_guard(Vector2.ZERO, Vector2.RIGHT, HERE + Vector2.RIGHT * LightShield.HURLED_FROM)
	assert_true(run.fight.boss.light_shield.is_up, "too far away")
	run.hurl_guard(Vector2.ZERO, Vector2.RIGHT.rotated(0.2), HERE)
	assert_false(run.fight.boss.light_shield.is_up)


func test_the_shield_comes_back() -> void:
	_weaken_to(0.65)
	run.fight.boss.light_shield.shatter()
	run.tick(LightShield.DOWN_SECONDS - 0.1)
	assert_false(run.fight.boss.light_shield.is_up)
	run.tick(0.2)
	assert_true(run.fight.boss.light_shield.is_up)


func test_in_the_end_he_has_none() -> void:
	_weaken_to(0.65)
	run.fight.boss.light_shield.shatter()
	_weaken_to(0.3)
	assert_eq(run.fight.boss.stages.current, 3)
	assert_null(run.fight.boss.light_shield)
	assert_false(_strike(10).blocked)


func test_whoever_is_open_feels_twice_as_much() -> void:
	var before := _strike(10).damage
	run.open_boss(2.0)
	assert_eq(_strike(10).damage, before * ArenaSession.OPEN_FACTOR)
	run.tick(2.1)
	assert_eq(_strike(10).damage, before)


func test_the_light_that_flows_back_fills_the_special() -> void:
	assert_false(run.is_special_ready)
	run.light_flows_back()
	assert_true(run.is_special_ready)


func test_the_edges_know_the_nearest_way_out() -> void:
	var edges := BrokenEdges.new([
		BrokenEdges.Gap.new(Vector2(0, 8), Vector2.DOWN, 2.0),
		BrokenEdges.Gap.new(Vector2(12, 0), Vector2.RIGHT, 2.0)])
	assert_eq(edges.nearest_way_out(Vector2(0, 5)), Vector2(0, 3))
	assert_eq(edges.nearest_way_out(Vector2(10, 0)), Vector2(2, 0))
	assert_eq(BrokenEdges.new([]).nearest_way_out(Vector2.ZERO), Vector2.ZERO)
