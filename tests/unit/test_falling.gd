extends GutTest
## Whoever is thrown over a broken edge falls out of the world. The heavy ones cling to it once.

const ID := 7

var run: RunSession


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.new(), ScriptedRandom.new([0]))


func _add(kind: StringName) -> ArenaSession.Combatant:
	run.add_enemy(ID, kind)
	return run.fight._enemies[ID]


func test_a_light_enemy_falls_at_once_and_pays_like_any_other() -> void:
	var kind := EnemyCatalog.find(EnemyCatalog.HOLLOW_ARMOUR)
	_add(kind.id)
	watch_signals(run)
	var report := run.fell(ID)
	assert_true(report.hits[0].died)
	assert_true(report.hits[0].fell)
	assert_eq(report.points_awarded, kind.points)
	assert_eq(run.wallet.balance, report.gold)
	assert_gt(report.gold, 0)
	assert_signal_emitted(run, "enemies_slain")
	assert_eq(run.fight.count_alive(), {} as Dictionary[StringName, int])


func test_a_heavy_enemy_clings_once_and_falls_the_second_time() -> void:
	_add(EnemyCatalog.SHIELDBEARER)
	var first := run.fell(ID)
	assert_eq(first.hits, [] as Array[StrikeReport.Hit])
	assert_eq(first.clung, [ID] as Array[int])
	assert_true(run.fell(ID).hits[0].died)


func test_every_elite_clings_and_no_common_horde_does() -> void:
	for id: StringName in EnemyCatalog._kinds:
		var kind := EnemyCatalog.find(id)
		if kind.is_elite and not kind.is_image:
			assert_true(kind.clings, id)
		if kind.is_horde:
			assert_false(kind.clings, id)


func test_a_shield_is_of_no_use_to_whoever_clings() -> void:
	_add(EnemyCatalog.SHIELDBEARER)
	run.fell(ID)
	var from_ahead := ArenaSession.Target.new(ID, Vector2.RIGHT, 0.5, Vector2.LEFT)
	var blow := Swing.new([PlacedBeam.new(LineBeam.new(3.0, 1.0, 5), Vector2.ZERO, Vector2.RIGHT)])
	assert_false(run.strike(blow, [from_ahead]).hits[0].blocked)
	run.tick(ArenaSession.CLINGING_SECONDS + 0.01)
	assert_true(run.strike(blow, [from_ahead]).hits[0].blocked, "it stands again")


func test_whoever_would_rise_again_does_not_come_back_from_below() -> void:
	_add(EnemyCatalog.FROZEN_SOLDIER)
	var report := run.fell(ID)
	assert_true(report.hits[0].died)
	assert_false(report.hits[0].became_statue)


func test_whoever_is_gone_already_falls_no_more() -> void:
	assert_eq(run.fell(ID).hits, [] as Array[StrikeReport.Hit])


func test_whoever_runs_over_the_edge_by_itself_cannot_cling() -> void:
	_add(EnemyCatalog.RAM_BEARER)
	var report := run.ran_over(ID)
	assert_eq(report.clung, [] as Array[int])
	assert_true(report.hits[0].fell)


func test_a_ram_bearer_that_is_thrown_clings_like_the_other_heavy_ones() -> void:
	_add(EnemyCatalog.RAM_BEARER)
	assert_eq(run.fell(ID).clung, [ID] as Array[int])


func test_the_palace_sends_whelps_in_packs_and_has_crowned_ones_of_its_own() -> void:
	var whelp := EnemyCatalog.find(EnemyCatalog.STONE_WHELP)
	assert_true(whelp.is_horde)
	assert_false(whelp.clings)
	for id: StringName in [
		EnemyCatalog.ELITE_HOLLOW_ARMOUR, EnemyCatalog.ELITE_RAM_BEARER, EnemyCatalog.ELITE_CHAIN_WARDEN]:
		assert_true(EnemyCatalog.find(id).is_elite, id)
		assert_true(EnemyCatalog.find(id).clings, id)
