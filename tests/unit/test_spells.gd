extends GutTest
## Spells in a fight: ice freezes and shatters, flames burn and leap once.

const HEALTH := 40

var session: ArenaSession
var _targets: Array[ArenaSession.Target] = []


func before_each() -> void:
	session = ArenaSession.new(TestSwords.dawn(), Inventory.new(), FakeWalls.none())
	_targets = []


func _add(id: int, position: Vector2, kind := EnemyKind.new(&"dummy", HEALTH, 30)) -> void:
	session.add_enemy(id, kind)
	_targets.append(ArenaSession.Target.new(id, position, 0.4, Vector2.LEFT))


func _add_boss(position: Vector2) -> void:
	_add(1, position, EnemyCatalog.find(EnemyCatalog.EMBER_GOLEM))
	session.tick(BossStages.CHANGE_SECONDS, true)


func _cast(id: StringName) -> Array[int]:
	return session.cast(Spell.find(id), Vector2.ZERO, Vector2.RIGHT, _targets)


func _strike() -> StrikeReport:
	var beam := ArcBeam.new(4.0, 120.0, 10, false)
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


func test_the_ice_wave_reaches_everyone_around() -> void:
	_add(1, Vector2(3, 0))
	_add(2, Vector2(-5, 0))
	_add(3, Vector2(0, 7))
	assert_eq(_cast(Spell.ICE_WAVE), [1, 2] as Array[int])


func test_a_frozen_enemy_shatters_at_the_first_blow() -> void:
	_add(1, Vector2(2, 0))
	_cast(Spell.ICE_WAVE)
	var hit := _strike().hits[0]
	assert_true(hit.shattered)
	assert_true(hit.died)
	assert_eq(hit.points_awarded, 30)


func test_ice_makes_a_shield_useless() -> void:
	_add(1, Vector2(2, 0), EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	_cast(Spell.ICE_WAVE)
	assert_true(_strike().hits[0].died)


func test_a_trap_shatters_the_frozen_too() -> void:
	_add(1, Vector2(2, 0))
	_cast(Spell.ICE_WAVE)
	assert_true(session.damage_enemies([1], 5).hits[0].shattered)


func test_ice_melts_after_a_while() -> void:
	_add(1, Vector2(2, 0))
	_cast(Spell.ICE_WAVE)
	session.tick(Frost.SECONDS + 0.01, true)
	var hit := _strike().hits[0]
	assert_false(hit.shattered)
	assert_false(hit.died)


func test_a_boss_does_not_freeze() -> void:
	_add_boss(Vector2(2, 0))
	assert_eq(_cast(Spell.ICE_WAVE), [] as Array[int])
	assert_false(_strike().hits[0].died)


func test_the_flame_wave_sets_fire_to_those_ahead() -> void:
	_add(1, Vector2(6, 0))
	_add(2, Vector2(-2, 0))
	assert_eq(_cast(Spell.FLAME_WAVE), [1] as Array[int])


func test_fire_bites_for_four_seconds() -> void:
	_add(1, Vector2(3, 0))
	_cast(Spell.FLAME_WAVE)
	assert_eq(_burn(0.4).size(), 0)
	var hits := _burn(8.0)
	assert_eq(hits.size(), 8)
	assert_eq(_damage_to(1, hits), 16)
	assert_eq(hits[0].source, StrikeReport.Source.BURN)


func test_fire_slays_and_pays() -> void:
	_add(1, Vector2(3, 0), EnemyCatalog.find(EnemyCatalog.RUNNER))
	_cast(Spell.FLAME_WAVE)
	var hits := _burn(4.1)
	assert_true(hits.back().died)
	assert_eq(hits.back().points_awarded, 30)
	assert_eq(session.count_alive(), {} as Dictionary[StringName, int])


func test_fire_leaps_to_a_neighbour_but_no_farther() -> void:
	_add(1, Vector2(6, 0))
	_add(2, Vector2(7.5, 0))
	_add(3, Vector2(9.0, 0))
	assert_eq(_cast(Spell.FLAME_WAVE), [1] as Array[int])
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
	_cast(Spell.FLAME_WAVE)
	assert_eq(_damage_to(1, _burn(4.1)), 64)


func test_fire_cannot_hurt_a_boss_that_is_changing() -> void:
	_add_boss(Vector2(3, 0))
	_cast(Spell.FLAME_WAVE)
	session.boss.stages.weakened_to(0.5)
	assert_true(session.boss.is_untouchable)
	assert_eq(_burn(0.6).size(), 0)
