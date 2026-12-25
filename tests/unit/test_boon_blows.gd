extends GutTest
## What boons do in a fight: a move's blow hands its element to everybody who survives it.

var run: RunSession
var _next_id := 0
var _targets: Array[ArenaSession.Target] = []


func before_each() -> void:
	_next_id = 0
	_targets = []
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	watch_signals(run)


func _own(ids: Array[StringName]) -> void:
	for id in ids:
		run.boons.add(BoonCatalog.find(id))


## Scribes live long and have no shield.
func _enter(place := Vector2(1, 0), kind := EnemyCatalog.SCRIBE) -> int:
	_next_id += 1
	run.add_enemy(_next_id, kind)
	_targets.append(ArenaSession.Target.new(_next_id, place, 0.4, Vector2.RIGHT))
	return _next_id


func _blow(kind := Swing.Kind.SLASH, damage := 1, is_finisher := false, reach := 3.0) -> Swing:
	return Swing.new(
		[PlacedBeam.new(ArcBeam.new(reach, 120.0, damage, is_finisher), Vector2.ZERO, Vector2.RIGHT)], kind)


func _finish(damage := 1) -> StrikeReport:
	return run.strike(_blow(Swing.Kind.SLASH, damage, true), _targets)


func _strike(kind := Swing.Kind.SLASH, damage := 1) -> StrikeReport:
	return run.strike(_blow(kind, damage), _targets)


func _worked(id: StringName) -> int:
	var count := 0
	for i in get_signal_emit_count(run, "power_worked"):
		count += int(get_signal_parameters(run, "power_worked", i)[0] == id)
	return count


func _health(id: int) -> int:
	return run.fight._enemies[id].health


func test_a_finisher_of_fire_sets_survivors_on_fire() -> void:
	_own([&"finisher_fire"])
	var survivor := _enter()
	_enter(Vector2(1.5, 0), EnemyCatalog.SWARMLING)
	assert_eq(_strike().caught_fire, [] as Array[int], "only the finisher carries it")
	assert_eq(_finish(10).caught_fire, [survivor] as Array[int])
	assert_eq(_worked(&"finisher_fire"), 1)
	assert_gt(run.burn(Burn.SECONDS_PER_BITE, _targets).hits.size(), 0)


func test_nobody_catches_fire_twice_at_once() -> void:
	_own([&"finisher_fire"])
	_enter()
	_finish()
	assert_eq(_finish().caught_fire.size(), 0)
	assert_eq(_worked(&"finisher_fire"), 1)


func test_ice_slows() -> void:
	_own([&"finisher_ice"])
	var id := _enter()
	var report := _finish()
	assert_eq(report.slowed, [id] as Array[int])
	assert_almost_eq(run.fight.slow_seconds_of(id), Chill.SECONDS, 0.001)
	assert_eq(_worked(&"finisher_ice"), 1)
	assert_eq(_worked(ItemCatalog.ICE_CORE), 0)


func test_ice_leaves_the_one_it_cannot_harm_alone() -> void:
	_own([&"finisher_ice", &"dash_ice"])
	_enter(Vector2(1, 0), EnemyCatalog.FROSTLING)
	var report := _finish()
	assert_eq(report.slowed.size() + report.froze.size(), 0)
	assert_eq(_worked(&"finisher_ice"), 0)


func test_a_pair_of_ice_freezes_for_a_second_and_the_next_blow_shatters() -> void:
	_own([&"finisher_ice", &"dash_ice"])
	var id := _enter()
	assert_eq(_finish().froze, [id] as Array[int])
	assert_almost_eq(run.fight.frozen_seconds_of(id), Boon.FROST_SECONDS, 0.001)
	var next := _strike()
	assert_true(next.hits[0].shattered)
	assert_true(next.hits[0].died)


func test_a_special_attack_of_ice_freezes_even_without_a_pair() -> void:
	_own([&"special_ice"])
	var id := _enter()
	assert_eq(_strike(Swing.Kind.SPECIAL).froze, [id] as Array[int])
	assert_almost_eq(run.fight.frozen_seconds_of(id), Frost.SECONDS, 0.001)


func test_a_boss_is_slowed_but_never_frozen() -> void:
	_own([&"special_ice", &"finisher_ice"])
	var id := _enter(Vector2(1, 0), EnemyCatalog.EMBER_GOLEM)
	run.tick(BossStages.CHANGE_SECONDS + 0.1)
	var report := _strike(Swing.Kind.SPECIAL)
	assert_eq(report.froze.size(), 0)
	assert_eq(report.slowed, [id] as Array[int])


func test_a_spark_leaps_to_the_two_nearest() -> void:
	_own([&"throw_spark"])
	_enter()
	var near := [_enter(Vector2(4.0, 0)), _enter(Vector2(4.2, 0))]
	var third := _enter(Vector2(4.6, 0))
	var report := _strike(Swing.Kind.THROWN)
	assert_eq(report.sparks.map(func(link: Chain.Link) -> int: return link.target_id), near)
	assert_eq(_health(near[0]), 40 - Boon.SPARK_DAMAGE)
	assert_eq(_health(third), 40)
	assert_eq(_worked(&"throw_spark"), 1)
	assert_eq(_worked(ItemCatalog.CHAIN_SPARK), 0)


func test_a_pair_of_sparks_leaps_to_four() -> void:
	_own([&"throw_spark", &"dash_spark"])
	_enter()
	for i in 5:
		_enter(Vector2(4.0 + i * 0.1, 0))
	assert_eq(_strike(Swing.Kind.THROWN).sparks.size(), 4)


func test_sparks_strike_nobody_twice_in_one_blow() -> void:
	_own([&"finisher_spark"])
	for i in 4:
		_enter(Vector2(1.0 + i * 0.3, 0))
	var report := _finish()
	var struck := report.sparks.map(func(link: Chain.Link) -> int: return link.target_id)
	assert_eq(struck.size(), 4)
	for id: int in struck:
		assert_eq(struck.count(id), 1)


func test_a_spark_finds_nobody_when_there_is_only_one() -> void:
	_own([&"finisher_spark"])
	_enter()
	assert_eq(_finish().sparks.size(), 0)
	assert_eq(_worked(&"finisher_spark"), 0)


func test_a_pair_of_fires_leaps_to_neighbours() -> void:
	_own([&"finisher_fire", &"dash_fire"])
	_enter(Vector2(2.9, 0))
	var neighbour := _enter(Vector2(4.4, 0))
	assert_eq(_finish().caught_fire.size(), 1)
	assert_eq(run.burn(Burn.SECONDS_PER_BITE, _targets).caught_fire, [neighbour] as Array[int])


func test_a_shield_keeps_the_element_away() -> void:
	_own([&"dash_fire"])
	run.add_enemy(1, EnemyCatalog.SHIELDBEARER)
	_targets = [ArenaSession.Target.new(1, Vector2(1, 0), 0.4, Vector2.LEFT)]
	assert_eq(_strike(Swing.Kind.DASH).caught_fire.size(), 0)


func test_whoever_has_just_turned_to_ice_is_left_alone() -> void:
	_own([&"finisher_fire"])
	_enter(Vector2(1, 0), EnemyCatalog.FROZEN_SOLDIER)
	var report := _finish(10)
	assert_true(report.hits[0].became_statue)
	assert_eq(report.caught_fire.size(), 0)


func test_the_path_of_a_dash_strikes_and_hands_on_its_element() -> void:
	_own([&"dash_fire"])
	var id := _enter()
	var report := run.path_struck([id], _targets)
	assert_eq(_health(id), 40 - Boon.PATH_DAMAGE)
	assert_eq(report.caught_fire, [id] as Array[int])
	assert_eq(_worked(&"dash_fire"), 1)


func test_the_path_adds_to_the_light_trail() -> void:
	_own([&"dash_fire"])
	run.inventory.add(ItemCatalog.find(ItemCatalog.LIGHT_TRAIL))
	var id := _enter()
	run.path_struck([id], _targets)
	assert_eq(_health(id), 40 - Boon.PATH_DAMAGE - RunSession.TRAIL_DAMAGE)


func test_a_path_without_either_harms_nobody() -> void:
	_own([&"throw_fire"])
	var id := _enter()
	assert_eq(run.path_struck([id], _targets).hits.size(), 0)


func test_whoever_dies_burning_bursts_with_the_ember_heart() -> void:
	_own([BoonCatalog.EMBER_HEART, &"finisher_fire"])
	_enter()
	var neighbour := _enter(Vector2(-0.9, 0))
	_finish()
	var report := _strike(Swing.Kind.SLASH, 100)
	assert_eq(report.blasts.size(), 1)
	assert_true(report.blasts[0].is_from_boon)
	assert_eq(_health(neighbour), 40 - DeathBlast.DAMAGE)
	assert_eq(report.caught_fire.size(), 0, "the burst passes no fire on")
	assert_eq(_worked(BoonCatalog.EMBER_HEART), 1)
	assert_eq(_worked(ItemCatalog.EMBER_SEED), 0)


func test_the_ember_heart_bursts_when_the_fire_itself_slays() -> void:
	_own([BoonCatalog.EMBER_HEART, &"finisher_fire"])
	_enter()
	_finish(39)
	assert_eq(run.burn(Burn.SECONDS_PER_BITE, _targets).blasts.size(), 1)


func test_whoever_dies_cold_does_not_burst() -> void:
	_own([BoonCatalog.EMBER_HEART])
	_enter()
	assert_eq(_strike(Swing.Kind.SLASH, 100).blasts.size(), 0)


func test_still_snow_slows_everybody_around_a_perfect_dodge() -> void:
	_own([BoonCatalog.STILL_SNOW])
	var near := _enter(Vector2(4.0, 0))
	_enter(Vector2(7.0, 0))
	assert_eq(run.dodge_perfectly(Vector2.ZERO, _targets).slowed, [near] as Array[int])
	assert_eq(_worked(BoonCatalog.STILL_SNOW), 1)


func test_a_perfect_dodge_slows_nobody_without_it() -> void:
	_enter()
	assert_eq(run.dodge_perfectly(Vector2.ZERO, _targets).slowed.size(), 0)


func test_shadow_step_gives_the_dash_back_to_whoever_slays_soon_after() -> void:
	_own([BoonCatalog.SHADOW_STEP])
	_enter()
	_strike(Swing.Kind.SLASH, 100)
	assert_signal_not_emitted(run, "dash_returned", "nobody has dashed")
	run.dash_began()
	_enter()
	_strike(Swing.Kind.SLASH, 100)
	assert_signal_emit_count(run, "dash_returned", 1)
	_enter()
	_strike(Swing.Kind.SLASH, 100)
	assert_signal_emit_count(run, "dash_returned", 1, "once for every dash")
	assert_eq(_worked(BoonCatalog.SHADOW_STEP), 1)


func test_shadow_step_waits_only_a_moment() -> void:
	_own([BoonCatalog.SHADOW_STEP])
	run.dash_began()
	run.tick(Dash.ACTIVE_SECONDS + ShadowStep.SECONDS + 0.01)
	_enter()
	_strike(Swing.Kind.SLASH, 100)
	assert_signal_not_emitted(run, "dash_returned")


func test_harm_of_another_boon_does_not_bring_the_dash_back() -> void:
	_own([BoonCatalog.SHADOW_STEP, &"dash_fire"])
	run.dash_began()
	run.path_struck([_enter(Vector2(1, 0), EnemyCatalog.SWARMLING)], _targets)
	assert_signal_not_emitted(run, "dash_returned")


func test_crown_light_begins_to_fill_after_a_great_special_attack() -> void:
	_own([BoonCatalog.CROWN_LIGHT])
	for i in 4:
		_enter()
	_strike(Swing.Kind.SPECIAL, 100)
	assert_eq(run.special_ratio, 0.0)
	for i in 5:
		_enter()
	_strike(Swing.Kind.SPECIAL, 100)
	assert_almost_eq(run.special_ratio, BoonCatalog.CROWN_LIGHT_SHARE, 0.001)
	assert_eq(_worked(BoonCatalog.CROWN_LIGHT), 1)


func test_nothing_works_without_boons() -> void:
	_enter()
	_enter(Vector2(1.5, 0))
	run.dash_began()
	_finish()
	_strike(Swing.Kind.SPECIAL, 100)
	assert_signal_not_emitted(run, "power_worked")


func test_whoever_a_spark_slays_sets_off_nothing_more() -> void:
	_own([&"throw_spark", BoonCatalog.EMBER_HEART])
	run.inventory.add(ItemCatalog.find(ItemCatalog.EMBER_SEED))
	_enter()
	var weak := _enter(Vector2(4.0, 0), EnemyCatalog.SWARMLING)
	Elements.burn(run.fight, [weak])
	_enter(Vector2(4.4, 0))
	var report := _strike(Swing.Kind.THROWN)
	assert_eq(report.kill_count, 1)
	assert_eq(report.blasts.size(), 0)
	assert_eq(report.sparks.size(), 2)
