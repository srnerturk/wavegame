extends GutTest
## Some enemies laugh at one element and suffer twice from the other.

var fight: ArenaSession
var inventory: Inventory
var ice := Spell.find(Spell.ICE_WAVE)
var flame := Spell.find(Spell.FLAME_WAVE)


func before_each() -> void:
	inventory = Inventory.new()
	fight = ArenaSession.new(TestSwords.dawn(), inventory, FakeWalls.none())


func _enter(id: int, kind: StringName, place := Vector2(1, 0)) -> ArenaSession.Target:
	fight.add_enemy(id, EnemyCatalog.find(kind))
	return ArenaSession.Target.new(id, place, 0.4)


func _cast(spell: Spell, targets: Array[ArenaSession.Target]) -> Array[int]:
	return fight.cast(spell, Vector2.ZERO, Vector2.RIGHT, targets)


func test_the_frostling_does_not_freeze() -> void:
	assert_eq(_cast(ice, [_enter(1, EnemyCatalog.FROSTLING)]), [] as Array[int])


func test_fire_bites_the_frostling_twice_as_hard() -> void:
	var targets: Array[ArenaSession.Target] = [_enter(1, EnemyCatalog.FROSTLING)]
	assert_eq(_cast(flame, targets), [1] as Array[int])
	assert_eq(fight.burn(Burn.SECONDS_PER_BITE, targets).hits[0].damage, Burn.DAMAGE * 2)


func test_the_emberling_does_not_burn_nor_catch_fire() -> void:
	var emberling := _enter(1, EnemyCatalog.EMBERLING)
	assert_eq(_cast(flame, [emberling]), [] as Array[int])
	var runner := _enter(2, EnemyCatalog.RUNNER, Vector2(1.5, 0))
	_cast(flame, [runner])
	var report := fight.burn(Burn.SECONDS_PER_BITE, [emberling, runner])
	assert_eq(report.caught_fire, [] as Array[int])
	assert_eq(report.hits.size(), 1)


func test_ice_holds_the_emberling_twice_as_long() -> void:
	_cast(ice, [_enter(1, EnemyCatalog.EMBERLING), _enter(2, EnemyCatalog.RUNNER)])
	assert_almost_eq(fight.frozen_seconds_of(1), Frost.SECONDS * 2.0, 0.001)
	assert_almost_eq(fight.frozen_seconds_of(2), Frost.SECONDS, 0.001)


func test_the_ice_core_slows_by_the_same_measure() -> void:
	inventory.add(ItemCatalog.find(ItemCatalog.ICE_CORE))
	var swing := Swing.single(ArcBeam.new(4.0, 120.0, 1, false), Vector2.ZERO, Vector2.RIGHT)
	var hits := fight.strike(swing, [
		_enter(1, EnemyCatalog.FROSTLING), _enter(2, EnemyCatalog.EMBERLING), _enter(3, EnemyCatalog.RUNNER),
	]).hits
	var seconds := {}
	for hit in hits:
		seconds[hit.enemy_id] = hit.slow_seconds
	assert_eq(seconds, {1: 0.0, 2: Chill.SECONDS * 2.0, 3: Chill.SECONDS})
