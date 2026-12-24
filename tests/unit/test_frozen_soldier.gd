extends GutTest
## Slain once, it stands as a statue of ice and comes back, unless somebody breaks it first.

const SOLDIER := EnemyCatalog.FROZEN_SOLDIER

var inventory: Inventory
var fight: ArenaSession


func before_each() -> void:
	inventory = Inventory.new()
	fight = ArenaSession.new(TestSwords.dawn(), inventory, FakeWalls.none())
	fight.add_enemy(1, EnemyCatalog.find(SOLDIER))


func _hit(damage: int, source := StrikeReport.Source.BEAM) -> StrikeReport.Hit:
	return fight.damage_enemies([1], damage, source).hits[0]


func _health() -> int:
	return EnemyCatalog.find(SOLDIER).health


func test_the_first_death_only_turns_it_to_ice() -> void:
	var hit := _hit(_health())
	assert_false(hit.died)
	assert_true(hit.became_statue)
	assert_eq(hit.points_awarded, 0)
	assert_eq(fight.count_alive()[SOLDIER], 1, "the room is not won yet")
	assert_almost_eq(fight.frozen_seconds_of(1), Frost.STATUE_SECONDS, 0.001)


func test_any_blow_breaks_the_statue_for_good() -> void:
	_hit(_health())
	var hit := _hit(1)
	assert_true(hit.died)
	assert_true(hit.shattered)
	assert_gt(hit.points_awarded, 0)
	assert_true(fight.count_alive().is_empty())


func test_it_comes_back_whole_but_only_once() -> void:
	_hit(_health())
	fight.tick(Frost.STATUE_SECONDS + 0.01, true)
	assert_false(_hit(_health() - 1).died, "as strong as before")
	var last := _hit(1)
	assert_true(last.died)
	assert_false(last.became_statue)


func test_a_blow_that_does_not_slay_leaves_it_as_it_is() -> void:
	assert_false(_hit(_health() - 1).became_statue)
	assert_eq(fight.frozen_seconds_of(1), 0.0)


func test_fire_leaves_nothing_that_could_rise() -> void:
	assert_true(_hit(_health(), StrikeReport.Source.BURN).died)


func test_whoever_burns_does_not_turn_to_ice() -> void:
	fight.ignite([1])
	assert_true(_hit(_health()).died)


func test_a_mighty_blow_breaks_it_at_once() -> void:
	assert_true(_hit(_health() * ArenaSession.OVERKILL_FACTOR).died)


func test_one_frozen_by_a_spell_shatters_like_everybody_else() -> void:
	fight.cast(Spell.find(Spell.ICE_WAVE), Vector2.ZERO, Vector2.RIGHT, [ArenaSession.Target.new(1, Vector2(1, 0), 0.4)])
	assert_true(_hit(1).died)


func test_nobody_else_rises() -> void:
	fight.add_enemy(2, EnemyCatalog.find(EnemyCatalog.RUNNER))
	assert_true(fight.damage_enemies([2], 10).hits[0].died)


func test_its_elite_rises_too() -> void:
	var elite := EnemyCatalog.find(EnemyCatalog.ELITE_SOLDIER)
	assert_true(elite.is_elite)
	assert_true(elite.rises_again)
	assert_eq(elite.body, SOLDIER)


func test_turning_to_ice_is_heard() -> void:
	var report := fight.damage_enemies([1], _health())
	assert_true(StrikeSounds.FREEZE in StrikeSounds.aftermath(report))


func test_the_bell_wakes_every_statue() -> void:
	fight.add_enemy(2, EnemyCatalog.find(SOLDIER))
	_hit(_health())
	assert_eq(fight.wake_statues(), [1] as Array[int])
	assert_eq(fight.frozen_seconds_of(1), 0.0)
	assert_eq(fight.wake_statues(), [] as Array[int], "it stands only once")


func test_whoever_the_bell_woke_can_rise_once_more() -> void:
	_hit(_health())
	fight.wake_statues()
	assert_true(_hit(_health()).became_statue)
	fight.tick(Frost.STATUE_SECONDS + 0.01, true)
	assert_true(_hit(_health()).died, "without the bell the next death is the last")


func test_the_bell_does_not_melt_the_ice_of_a_spell() -> void:
	_hit(_health())
	fight.tick(Frost.STATUE_SECONDS + 0.01, true)
	fight.cast(Spell.find(Spell.ICE_WAVE), Vector2.ZERO, Vector2.RIGHT, [ArenaSession.Target.new(1, Vector2(1, 0), 0.4)])
	assert_eq(fight.wake_statues(), [] as Array[int])
	assert_gt(fight.frozen_seconds_of(1), 0.0)
