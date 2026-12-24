extends GutTest

const RUNNER_HEALTH := 10
const RUNNER_POINTS := 30
const RADIUS := 0.4

var session: ArenaSession
var inventory: Inventory


func before_each() -> void:
	inventory = Inventory.new()
	session = ArenaSession.new(TestSwords.dawn(), inventory, FakeWalls.none())


func _target(id: int, position: Vector2) -> ArenaSession.Target:
	return ArenaSession.Target.new(id, position, RADIUS)


func _runner(id: int, position: Vector2, health: int = RUNNER_HEALTH) -> ArenaSession.Target:
	session.add_enemy(id, EnemyKind.new(&"dummy", health, RUNNER_POINTS))
	return _target(id, position)


## Looks at the player, so the shield is between them.
func _shieldbearer(id: int, position: Vector2, facing := Vector2.LEFT) -> ArenaSession.Target:
	session.add_enemy(id, EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	return ArenaSession.Target.new(id, position, RADIUS, facing)


func _finisher() -> Swing:
	return Swing.single(ArcBeam.new(4.0, 180.0, 15, true), Vector2.ZERO, Vector2.RIGHT)


## A crowd in front of the player, farther away with every id.
func _crowd(count: int) -> Array[ArenaSession.Target]:
	var targets: Array[ArenaSession.Target] = []
	for id in count:
		targets.append(_runner(id, Vector2(1.0 + id * 0.05, 0)))
	return targets


func _strike(targets: Array[ArenaSession.Target]) -> StrikeReport:
	var beam := ArcBeam.new(4.0, 120.0, 10, false)
	return session.strike(Swing.single(beam, Vector2.ZERO, Vector2.RIGHT), targets)


func _own_ember_seed() -> void:
	inventory.add(ItemCatalog.find(ItemCatalog.EMBER_SEED))


func test_a_lethal_strike_kills_and_scores() -> void:
	var report := _strike(_crowd(1))
	assert_eq(report.hits.size(), 1)
	assert_eq(report.hits[0].enemy_id, 0)
	assert_eq(report.hits[0].damage, 10)
	assert_eq(report.hits[0].points_awarded, 30)
	assert_eq(report.hits[0].multiplier, 1)
	assert_eq(report.hits[0].source, StrikeReport.Source.BEAM)
	assert_true(report.hits[0].died)
	assert_eq(session.total_score, 30)


func test_enemies_outside_the_beam_are_spared() -> void:
	assert_eq(_strike([_runner(0, Vector2(-3, 0))]).hits.size(), 0)


func test_a_tough_enemy_survives_the_first_strike() -> void:
	var tough := _runner(7, Vector2(2, 0), 15)
	var first := _strike([tough])
	assert_false(first.hits[0].died)
	assert_eq(first.hits[0].points_awarded, 0)
	assert_true(_strike([tough]).hits[0].died)
	assert_eq(session.total_score, 30)


func test_each_kill_scores_with_the_multiplier_reached_so_far() -> void:
	var report := _strike(_crowd(6))
	assert_eq(report.hits[4].points_awarded, 30)
	assert_eq(report.hits[5].points_awarded, 60)
	assert_eq(report.hits[5].multiplier, 2)
	assert_eq(session.total_score, 210)


func test_kills_are_scored_nearest_first() -> void:
	var targets := _crowd(4)
	targets.reverse()
	var ids: Array[int] = []
	for hit in _strike(targets).hits:
		ids.append(hit.enemy_id)
	assert_eq(ids, [0, 1, 2, 3] as Array[int])


func test_dead_and_unknown_enemies_are_ignored() -> void:
	var targets := _crowd(1)
	_strike(targets)
	assert_eq(_strike(targets).hits.size(), 0)
	assert_eq(_strike([_target(99, Vector2(1, 0))]).hits.size(), 0)
	assert_eq(session.total_score, 30)


func test_being_hit_breaks_the_combo_but_keeps_the_score() -> void:
	_strike(_crowd(5))
	assert_eq(session.multiplier, 2)
	session.break_combo()
	assert_eq(session.multiplier, 1)
	assert_eq(session.total_score, 150)


func test_hitting_a_survivor_keeps_the_combo_alive() -> void:
	_strike(_crowd(5))
	session.tick(3.9, true)
	_strike([_runner(7, Vector2(1, 0), 100)])
	session.tick(3.9, true)
	assert_eq(session.multiplier, 2)


func test_a_missed_swing_does_not_keep_the_combo_alive() -> void:
	_strike(_crowd(5))
	session.tick(3.9, true)
	_strike([])
	session.tick(0.1, true)
	assert_eq(session.multiplier, 1)


func test_the_combo_can_be_paused() -> void:
	_strike(_crowd(5))
	session.tick(60.0, false)
	assert_eq(session.multiplier, 2)


func test_swings_use_the_width_of_the_current_combo_tier() -> void:
	_strike(_crowd(45))
	assert_eq(session.tier, 3)
	var swing := session.try_swing(Vector2.ZERO, Vector2.RIGHT)
	assert_almost_eq(swing.main.beam.arc_degrees, 156.0, 0.001)


func test_swings_recover_as_time_passes() -> void:
	assert_not_null(session.try_swing(Vector2.ZERO, Vector2.RIGHT))
	assert_null(session.try_swing(Vector2.ZERO, Vector2.RIGHT))
	session.tick(0.4, false)
	assert_not_null(session.try_swing(Vector2.ZERO, Vector2.RIGHT))


func test_swings_carry_the_shape_of_owned_items() -> void:
	inventory.add(ItemCatalog.find(ItemCatalog.FORKED_LIGHT))
	var swing := session.try_swing(Vector2(1, 2), Vector2.DOWN)
	assert_eq(swing.beams.size(), 3)
	assert_eq(swing.main.origin, Vector2(1, 2))
	assert_eq(swing.main.direction, Vector2.DOWN)


func test_ember_seed_blasts_enemies_near_the_slain() -> void:
	_own_ember_seed()
	var report := _strike([
		_runner(0, Vector2(4, 0)), _runner(1, Vector2(6, 0)), _runner(2, Vector2(6.5, 0))
	])
	assert_eq(report.hits.size(), 2)
	assert_eq(report.hits[1].enemy_id, 1)
	assert_eq(report.hits[1].source, StrikeReport.Source.BLAST)
	assert_true(report.hits[1].died)
	assert_eq(report.blast_centers, [Vector2(4, 0)] as Array[Vector2])
	assert_eq(session.total_score, 60)


func test_a_blast_does_not_start_another_blast() -> void:
	_own_ember_seed()
	var report := _strike([
		_runner(0, Vector2(4, 0)), _runner(1, Vector2(6, 0)), _runner(2, Vector2(8, 0))
	])
	assert_eq(report.hits.size(), 2)


func test_two_blasts_hurt_a_tough_enemy_twice() -> void:
	_own_ember_seed()
	var report := _strike([
		_runner(0, Vector2(4, 0.5)), _runner(1, Vector2(4, -0.5)), _runner(2, Vector2(5.5, 0), 30)
	])
	var blasted := report.hits.filter(func(hit: StrikeReport.Hit) -> bool: return hit.enemy_id == 2)
	assert_eq(blasted.size(), 2)


func test_without_ember_seed_nothing_explodes() -> void:
	var report := _strike([_runner(0, Vector2(4, 0)), _runner(1, Vector2(6, 0))])
	assert_eq(report.hits.size(), 1)
	assert_eq(report.blast_centers.size(), 0)


func test_a_shield_blocks_the_beam_from_the_front() -> void:
	var hit := _strike([_shieldbearer(0, Vector2(2, 0))]).hits[0]
	assert_true(hit.blocked)
	assert_eq(hit.damage, 0)
	assert_false(hit.died)


func test_a_blocked_strike_keeps_the_combo_alive() -> void:
	_strike(_crowd(5))
	session.tick(3.9, true)
	_strike([_shieldbearer(9, Vector2(2, 0))])
	session.tick(3.9, true)
	assert_eq(session.multiplier, 2)


func test_a_shield_does_not_cover_the_back() -> void:
	var hit := _strike([_shieldbearer(0, Vector2(2, 0), Vector2.RIGHT)]).hits[0]
	assert_false(hit.blocked)
	assert_eq(hit.damage, 10)


func test_a_beam_reflected_from_behind_passes_the_shield() -> void:
	var beam := ArcBeam.new(4.0, 120.0, 10, false)
	var swing := Swing.new([
		PlacedBeam.new(beam, Vector2.ZERO, Vector2.RIGHT),
		PlacedBeam.new(beam.halved(), Vector2(4, 0), Vector2.LEFT),
	])
	var hit := session.strike(swing, [_shieldbearer(0, Vector2(2, 0))]).hits[0]
	assert_false(hit.blocked)
	assert_eq(hit.damage, 5)


func test_a_finisher_breaks_the_shield_for_good() -> void:
	var target := _shieldbearer(0, Vector2(2, 0))
	var hit := session.strike(_finisher(), [target]).hits[0]
	assert_true(hit.broke_shield)
	assert_eq(hit.damage, 15)
	assert_false(_strike([target]).hits[0].blocked)


func test_a_blast_ignores_the_shield() -> void:
	_own_ember_seed()
	var report := _strike([_runner(0, Vector2(3, 0)), _shieldbearer(1, Vector2(3.5, 0))])
	assert_eq(report.hits.back().source, StrikeReport.Source.BLAST)
	assert_eq(report.hits.back().damage, 10)


func test_hazard_kills_score_but_do_not_explode() -> void:
	_own_ember_seed()
	_runner(0, Vector2(4, 0))
	var report := session.damage_enemies([0, 99], 10)
	assert_eq(report.hits.size(), 1)
	assert_eq(report.hits[0].source, StrikeReport.Source.HAZARD)
	assert_true(report.hits[0].died)
	assert_eq(report.blast_centers.size(), 0)
	assert_eq(session.total_score, 30)


func test_ice_core_slows_only_wounded_survivors() -> void:
	inventory.add(ItemCatalog.find(ItemCatalog.ICE_CORE))
	var hits := _strike([
		_runner(0, Vector2(1, 0)), _runner(1, Vector2(2, 0), 30), _shieldbearer(2, Vector2(3, 0))
	]).hits
	assert_eq(hits[0].slow_seconds, 0.0, "slain")
	assert_eq(hits[1].slow_seconds, 2.0, "wounded")
	assert_eq(hits[2].slow_seconds, 0.0, "blocked")


func test_counts_the_living_by_kind() -> void:
	_shieldbearer(0, Vector2(2, 0))
	_shieldbearer(1, Vector2(2, 0))
	session.remove_enemy(1)
	assert_eq(session.count_alive(), {EnemyCatalog.SHIELDBEARER: 1} as Dictionary[StringName, int])
	assert_eq(session.total_score, 0)


func _own(id: StringName) -> void:
	inventory.add(ItemCatalog.find(id))


func _special() -> Swing:
	return Swing.special(BurstBeam.new(7.0, 40), Vector2.ZERO, Vector2.RIGHT)


func test_chain_spark_jumps_to_the_two_nearest_enemies_left_out() -> void:
	_own(ItemCatalog.CHAIN_SPARK)
	var report := _strike([
		_runner(0, Vector2(4, 0)), _runner(1, Vector2(5.5, 0)), _runner(2, Vector2(6, 0)),
		_runner(3, Vector2(6.5, 0)), _runner(4, Vector2(20, 0)),
	])
	assert_eq(report.hits.map(func(hit: StrikeReport.Hit) -> int: return hit.enemy_id), [0, 1, 2])
	assert_eq(report.hits[1].damage, 5)
	assert_eq(report.hits[1].source, StrikeReport.Source.CHAIN)
	assert_eq(report.chain_links.size(), 2)
	assert_eq(report.chain_links[0].from, Vector2(4, 0))
	assert_eq(report.chain_links[0].to, Vector2(5.5, 0))


func test_chain_spark_stays_within_four_meters() -> void:
	_own(ItemCatalog.CHAIN_SPARK)
	assert_eq(_strike([_runner(0, Vector2(4, 0)), _runner(1, Vector2(8.5, 0))]).hits.size(), 1)


func test_an_echo_chains_but_does_not_explode() -> void:
	_own(ItemCatalog.CHAIN_SPARK)
	_own_ember_seed()
	var echo := _finisher().echoed()
	var report := session.strike(echo, [_runner(0, Vector2(4, 0)), _runner(1, Vector2(5.5, 0))])
	assert_eq(report.blast_centers.size(), 0)
	assert_eq(report.hits.size(), 2)


func test_brittle_ice_hurts_more_only_while_slowed() -> void:
	_own(ItemCatalog.ICE_CORE)
	_own(ItemCatalog.BRITTLE_ICE)
	var tough := _runner(0, Vector2(2, 0), 100)
	assert_eq(_strike([tough]).hits[0].damage, 10)
	assert_eq(_strike([tough]).hits[0].damage, 15)
	session.tick(2.0, true)
	assert_eq(_strike([tough]).hits[0].damage, 10)


func test_more_power_strengthens_beams() -> void:
	var beam := ArcBeam.new(4.0, 120.0, 10)
	var swing := Swing.single(beam, Vector2.ZERO, Vector2.RIGHT)
	assert_eq(session.strike(swing, [_runner(0, Vector2(2, 0), 100)], 2.0).hits[0].damage, 20)


func test_a_special_breaks_shields() -> void:
	var hit := session.strike(_special(), [_shieldbearer(0, Vector2(5, 0))]).hits[0]
	assert_true(hit.broke_shield)
	assert_true(hit.died)


func test_greedy_light_raises_the_score() -> void:
	_own(ItemCatalog.GREEDY_LIGHT)
	assert_eq(_strike(_crowd(1)).points_awarded, 38)
	assert_eq(session.total_score, 38)


func test_every_item_together_still_ends() -> void:
	for item in ItemCatalog.all():
		inventory.add(item)
	var report := session.strike(_finisher(), _crowd(30))
	assert_eq(report.kill_count, 30)
	assert_lte(report.blast_centers.size(), 30)
