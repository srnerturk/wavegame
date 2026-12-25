extends GutTest
## Ice and fire on an enemy: ice freezes and shatters, flames burn and leap once. Items finish what they started.

const HEALTH := 40

var session: ArenaSession
var inventory: Inventory
var _targets: Array[ArenaSession.Target] = []


func before_each() -> void:
	inventory = Inventory.new()
	session = ArenaSession.new(TestSwords.dawn(), inventory, FakeWalls.none())
	_targets = []


func _add(id: int, position: Vector2, kind := EnemyKind.new(&"dummy", HEALTH, 30)) -> void:
	session.add_enemy(id, kind)
	_targets.append(ArenaSession.Target.new(id, position, 0.4, Vector2.LEFT))


func _add_boss(position: Vector2) -> void:
	_add(1, position, EnemyCatalog.find(EnemyCatalog.EMBER_GOLEM))
	session.tick(BossStages.CHANGE_SECONDS, true)


func _own(id: StringName) -> void:
	inventory.add(ItemCatalog.find(id))


func _strike(reach := 4.0) -> StrikeReport:
	var beam := ArcBeam.new(reach, 120.0, 10, false)
	return session.strike(Swing.single(beam, Vector2.ZERO, Vector2.RIGHT), _targets)


## Everything the flames do in this time, in steps like the game's own.
func _burn(seconds: float) -> Array[StrikeReport.Hit]:
	var hits: Array[StrikeReport.Hit] = []
	for i in roundi(seconds * 60.0):
		hits.append_array(session.burn(1.0 / 60.0, _targets).hits)
	return hits


func _damage_to(id: int, hits: Array[StrikeReport.Hit]) -> int:
	return hits.filter(func(hit: StrikeReport.Hit) -> bool: return hit.enemy_id == id).reduce(
		func(sum: int, hit: StrikeReport.Hit) -> int: return sum + hit.damage, 0)


func test_a_frozen_enemy_shatters_at_the_first_blow() -> void:
	_add(1, Vector2(2, 0))
	Elements.freeze(session, [1])
	var hit := _strike().hits[0]
	assert_true(hit.shattered)
	assert_true(hit.died)
	assert_eq(hit.points_awarded, 30)


func test_ice_makes_a_shield_useless() -> void:
	_add(1, Vector2(2, 0), EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	Elements.freeze(session, [1])
	assert_true(_strike().hits[0].died)


func test_a_trap_shatters_the_frozen_too() -> void:
	_add(1, Vector2(2, 0))
	Elements.freeze(session, [1])
	assert_true(session.damage_enemies([1], 5).hits[0].shattered)


func test_ice_melts_after_a_while() -> void:
	_add(1, Vector2(2, 0))
	Elements.freeze(session, [1])
	session.tick(Frost.SECONDS + 0.01, true)
	var hit := _strike().hits[0]
	assert_false(hit.shattered)
	assert_false(hit.died)


func test_a_boss_does_not_freeze() -> void:
	_add_boss(Vector2(2, 0))
	assert_eq(Elements.freeze(session, [1]), [] as Array[int])
	assert_false(_strike().hits[0].died)


func test_fire_bites_for_four_seconds() -> void:
	_add(1, Vector2(3, 0))
	Elements.burn(session, [1])
	assert_eq(_burn(0.4).size(), 0)
	var hits := _burn(8.0)
	assert_eq(hits.size(), 8)
	assert_eq(_damage_to(1, hits), 16)
	assert_eq(hits[0].source, StrikeReport.Source.BURN)


func test_fire_slays_and_pays() -> void:
	_add(1, Vector2(3, 0), EnemyCatalog.find(EnemyCatalog.RUNNER))
	Elements.burn(session, [1])
	var hits := _burn(4.1)
	assert_true(hits.back().died)
	assert_eq(hits.back().points_awarded, 30)
	assert_eq(session.count_alive(), {} as Dictionary[StringName, int])


func test_fire_leaps_to_a_neighbour_but_no_farther() -> void:
	_add(1, Vector2(6, 0))
	_add(2, Vector2(7.5, 0))
	_add(3, Vector2(9.0, 0))
	assert_eq(Elements.burn(session, [1]), [1] as Array[int])
	var caught: Array[int] = []
	var hits: Array[StrikeReport.Hit] = []
	for i in 600:
		var report := session.burn(1.0 / 60.0, _targets)
		caught.append_array(report.caught_fire)
		hits.append_array(report.hits)
	assert_eq(caught, [2] as Array[int])
	assert_eq(_damage_to(2, hits), 16)
	assert_eq(_damage_to(3, hits), 0)


func test_a_boss_burns_four_times_as_hot() -> void:
	_add_boss(Vector2(3, 0))
	Elements.burn(session, [1])
	assert_eq(_damage_to(1, _burn(4.1)), 64)


func test_fire_cannot_hurt_a_boss_that_is_changing() -> void:
	_add_boss(Vector2(3, 0))
	Elements.burn(session, [1])
	session.boss.stages.weakened_to(0.5)
	assert_true(session.boss.is_untouchable)
	assert_eq(_burn(0.6).size(), 0)


func test_the_blast_of_a_shattered_enemy_freezes_who_survives_it() -> void:
	_own(ItemCatalog.EMBER_SEED)
	_add(1, Vector2(1.5, 0), EnemyCatalog.find(EnemyCatalog.RUNNER))
	_add(2, Vector2(3.4, 0), EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	_add(3, Vector2(3.4, 0.5), EnemyCatalog.find(EnemyCatalog.FROSTLING))
	Elements.freeze(session, [1])
	var report := _strike(2.0)
	assert_eq(report.blasts[0].element, EnemyKind.Element.ICE)
	assert_eq(report.froze, [2] as Array[int])
	assert_almost_eq(session.frozen_seconds_of(2), Frost.SECONDS, 0.001)


func test_a_blast_without_an_element_neither_freezes_nor_burns() -> void:
	_own(ItemCatalog.EMBER_SEED)
	_add(1, Vector2(1.5, 0), EnemyCatalog.find(EnemyCatalog.RUNNER))
	_add(2, Vector2(3.4, 0), EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	var report := _strike(2.0)
	assert_eq(report.blasts[0].element, EnemyKind.Element.NONE)
	assert_eq(report.froze, [] as Array[int])
	assert_eq(report.caught_fire, [] as Array[int])


func test_who_was_frozen_and_slain_in_one_blow_is_not_called_frozen() -> void:
	_own(ItemCatalog.EMBER_SEED)
	_add(1, Vector2(1.5, 0.3), EnemyCatalog.find(EnemyCatalog.RUNNER))
	_add(2, Vector2(1.5, -0.3), EnemyCatalog.find(EnemyCatalog.RUNNER))
	_add(3, Vector2(3.4, 0), EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	Elements.freeze(session, [1, 2])
	var report := _strike(2.0)
	assert_eq(report.kill_count, 3, "the second blast shatters what the first one froze")
	assert_eq(report.froze, [] as Array[int])


func test_the_blast_of_a_burning_enemy_spreads_the_fire() -> void:
	_own(ItemCatalog.EMBER_SEED)
	_add(1, Vector2(1.5, 0), EnemyCatalog.find(EnemyCatalog.RUNNER))
	_add(2, Vector2(3.6, 0), EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	Elements.burn(session, [1])
	var report := _strike(2.0)
	assert_eq(report.blasts[0].element, EnemyKind.Element.FIRE)
	assert_eq(report.caught_fire, [2] as Array[int])


func test_an_enemy_that_burns_to_death_blasts_too() -> void:
	_own(ItemCatalog.EMBER_SEED)
	_add(1, Vector2(1.5, 0), EnemyCatalog.find(EnemyCatalog.SWARMLING))
	_add(2, Vector2(3.6, 0), EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	Elements.burn(session, [1])
	var blasts := 0
	var caught: Array[int] = []
	for i in 6:
		var report := session.burn(Burn.SECONDS_PER_BITE, _targets)
		blasts += report.blasts.size()
		caught.append_array(report.caught_fire)
	assert_eq(blasts, 1)
	assert_eq(caught, [2] as Array[int])


func test_without_the_ember_seed_the_burnt_just_die() -> void:
	_add(1, Vector2(1.5, 0), EnemyCatalog.find(EnemyCatalog.SWARMLING))
	Elements.burn(session, [1])
	for i in 6:
		assert_eq(session.burn(Burn.SECONDS_PER_BITE, _targets).blasts.size(), 0)


func test_sparks_seek_the_frozen_first_and_from_farther_away() -> void:
	_own(ItemCatalog.CHAIN_SPARK)
	_add(1, Vector2(7.5, 0), EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	Elements.freeze(session, [1])
	_add(2, Vector2(1.5, 0), EnemyCatalog.find(EnemyCatalog.SCRIBE))
	_add(3, Vector2(3.0, 0), EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	_add(4, Vector2(3.5, 0), EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	var report := _strike(2.0)
	var ids := report.chain_links.map(func(link: Chain.Link) -> int: return link.target_id)
	assert_eq(ids, [1, 3])
