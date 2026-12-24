extends GutTest
## What a spell started, an item finishes.

var fight: ArenaSession
var inventory: Inventory
var _targets: Array[ArenaSession.Target] = []


func before_each() -> void:
	inventory = Inventory.new()
	fight = ArenaSession.new(TestSwords.dawn(), inventory, FakeWalls.none())
	_targets = []


func _own(id: StringName) -> void:
	inventory.add(ItemCatalog.find(id))


func _add(id: int, place: Vector2, kind: StringName) -> void:
	fight.add_enemy(id, EnemyCatalog.find(kind))
	_targets.append(ArenaSession.Target.new(id, place, 0.4))


## Reaches only what stands close.
func _cast_on_the_first(spell: StringName) -> void:
	fight.cast(Spell.find(spell), Vector2.ZERO, Vector2.RIGHT, [_targets[0]])


func _strike(damage: int = 10) -> StrikeReport:
	return fight.strike(
		Swing.single(ArcBeam.new(2.0, 120.0, damage, false), Vector2.ZERO, Vector2.RIGHT), _targets)


func test_the_blast_of_a_shattered_enemy_freezes_who_survives_it() -> void:
	_own(ItemCatalog.EMBER_SEED)
	_add(1, Vector2(1.5, 0), EnemyCatalog.RUNNER)
	_add(2, Vector2(3.4, 0), EnemyCatalog.SHIELDBEARER)
	_add(3, Vector2(3.4, 0.5), EnemyCatalog.FROSTLING)
	_cast_on_the_first(Spell.ICE_WAVE)
	var report := _strike()
	assert_eq(report.blasts[0].element, EnemyKind.Element.ICE)
	assert_eq(report.froze, [2] as Array[int])
	assert_almost_eq(fight.frozen_seconds_of(2), Frost.SECONDS, 0.001)


func test_a_blast_without_a_spell_neither_freezes_nor_burns() -> void:
	_own(ItemCatalog.EMBER_SEED)
	_add(1, Vector2(1.5, 0), EnemyCatalog.RUNNER)
	_add(2, Vector2(3.4, 0), EnemyCatalog.SHIELDBEARER)
	var report := _strike()
	assert_eq(report.blasts[0].element, EnemyKind.Element.NONE)
	assert_eq(report.froze, [] as Array[int])
	assert_eq(report.caught_fire, [] as Array[int])


func test_who_was_frozen_and_slain_in_one_blow_is_not_called_frozen() -> void:
	_own(ItemCatalog.EMBER_SEED)
	_add(1, Vector2(1.5, 0.3), EnemyCatalog.RUNNER)
	_add(2, Vector2(1.5, -0.3), EnemyCatalog.RUNNER)
	_add(3, Vector2(3.4, 0), EnemyCatalog.SHIELDBEARER)
	fight.cast(Spell.find(Spell.ICE_WAVE), Vector2.ZERO, Vector2.RIGHT, _targets.slice(0, 2))
	var report := _strike()
	assert_eq(report.kill_count, 3, "the second blast shatters what the first one froze")
	assert_eq(report.froze, [] as Array[int])


func test_the_blast_of_a_burning_enemy_spreads_the_fire() -> void:
	_own(ItemCatalog.EMBER_SEED)
	_add(1, Vector2(1.5, 0), EnemyCatalog.RUNNER)
	_add(2, Vector2(3.6, 0), EnemyCatalog.SHIELDBEARER)
	_cast_on_the_first(Spell.FLAME_WAVE)
	var report := _strike()
	assert_eq(report.blasts[0].element, EnemyKind.Element.FIRE)
	assert_eq(report.caught_fire, [2] as Array[int])


func test_an_enemy_that_burns_to_death_blasts_too() -> void:
	_own(ItemCatalog.EMBER_SEED)
	_add(1, Vector2(1.5, 0), EnemyCatalog.SWARMLING)
	_add(2, Vector2(3.6, 0), EnemyCatalog.SHIELDBEARER)
	_cast_on_the_first(Spell.FLAME_WAVE)
	var blasts := 0
	var caught: Array[int] = []
	for i in 6:
		var report := fight.burn(Burn.SECONDS_PER_BITE, _targets)
		blasts += report.blasts.size()
		caught.append_array(report.caught_fire)
	assert_eq(blasts, 1)
	assert_eq(caught, [2] as Array[int])


func test_without_the_ember_seed_the_burnt_just_die() -> void:
	_add(1, Vector2(1.5, 0), EnemyCatalog.SWARMLING)
	_cast_on_the_first(Spell.FLAME_WAVE)
	for i in 6:
		assert_eq(fight.burn(Burn.SECONDS_PER_BITE, _targets).blasts.size(), 0)


func test_sparks_seek_the_frozen_first_and_from_farther_away() -> void:
	_own(ItemCatalog.CHAIN_SPARK)
	_add(1, Vector2(7.5, 0), EnemyCatalog.SHIELDBEARER)
	_cast_on_the_first(Spell.ICE_WAVE)
	assert_almost_eq(fight.frozen_seconds_of(1), 0.0, 0.001, "out of reach of the spell")
	fight.cast(Spell.find(Spell.ICE_WAVE), Vector2(7, 0), Vector2.RIGHT, [_targets[0]])
	_add(2, Vector2(1.5, 0), EnemyCatalog.SHIELDBEARER)
	_add(3, Vector2(3.0, 0), EnemyCatalog.SHIELDBEARER)
	_add(4, Vector2(3.5, 0), EnemyCatalog.SHIELDBEARER)
	var report := _strike()
	var ids := report.chain_links.map(func(link: Chain.Link) -> int: return link.target_id)
	assert_eq(ids, [1, 3])


func test_the_trail_sets_fire_only_with_the_flame_spell(
	params: Array = use_parameters([[Spell.FLAME_WAVE, true], [Spell.ICE_WAVE, false], [&"", false]])
) -> void:
	var run := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	run.inventory.add(ItemCatalog.find(ItemCatalog.LIGHT_TRAIL))
	if params[0]:
		run.spells.learn(Spell.find(params[0]))
	run.add_enemy(1, EnemyCatalog.SHIELDBEARER)
	var report := run.trail_struck([1])
	assert_eq(report.caught_fire, ([1] if params[1] else []) as Array[int])
	assert_eq(run.is_trail_burning, params[1])


func test_the_table_knows_what_goes_together() -> void:
	assert_true(Reactions.exists(Spell.ICE_WAVE, ItemCatalog.EMBER_SEED))
	assert_true(Reactions.exists(Spell.ICE_WAVE, ItemCatalog.CHAIN_SPARK))
	assert_true(Reactions.exists(Spell.FLAME_WAVE, ItemCatalog.EMBER_SEED))
	assert_true(Reactions.exists(Spell.FLAME_WAVE, ItemCatalog.LIGHT_TRAIL))
	assert_false(Reactions.exists(Spell.FLAME_WAVE, ItemCatalog.CHAIN_SPARK))
