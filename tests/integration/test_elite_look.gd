extends GutTest
## An elite can be told apart by its size and by the crown above its head.

var spawner: EnemySpawner
var _spawned: Dictionary[StringName, Enemy] = {}


func before_each() -> void:
	_spawned = {}
	var prey := Node3D.new()
	add_child_autofree(prey)
	spawner = EnemySpawner.new()
	spawner.prey = prey
	spawner.spawned.connect(func(enemy: Enemy, kind: StringName) -> void: _spawned[kind] = enemy)
	add_child_autofree(spawner)


func test_every_kind_of_the_catalog_can_appear() -> void:
	for kind: StringName in EnemyCatalog._kinds:
		spawner.spawn([kind] as Array[StringName])
		assert_not_null(_spawned[kind], kind)


func test_an_elite_grows_larger_and_wears_a_crown(
	params: Array = use_parameters([
		[EnemyCatalog.ELITE_RUNNER, EnemyCatalog.RUNNER],
		[EnemyCatalog.ELITE_SOLDIER, EnemyCatalog.FROZEN_SOLDIER],
		[EnemyCatalog.ELITE_RAMPART_ARCHER, EnemyCatalog.RAMPART_ARCHER],
		[EnemyCatalog.ELITE_ARCHER, EnemyCatalog.ARCHER],
		[EnemyCatalog.ELITE_SHIELDBEARER, EnemyCatalog.SHIELDBEARER],
	])
) -> void:
	spawner.spawn([params[0], params[1]] as Array[StringName])
	await wait_seconds(Enemy.EMERGE_SECONDS + 0.2)
	var elite := _spawned[params[0]]
	var plain := _spawned[params[1]]
	assert_almost_eq(elite.get_node("Body").scale.x, Enemy.ELITE_SIZE, 0.01)
	assert_almost_eq(plain.get_node("Body").scale.x, 1.0, Enemy.SIZE_SPREAD + 0.01)
	var crowns := elite.find_children("*", "EliteCrown", true, false)
	assert_eq(crowns.size(), 1)
	assert_eq(plain.find_children("*", "EliteCrown", true, false).size(), 0)
	var crown: EliteCrown = crowns[0]
	assert_between(crown.position.y, 1.5, 3.2)
