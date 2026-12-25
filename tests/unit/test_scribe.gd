extends GutTest
## A scribe writes down the blows of the knight, and gives back their shape.

var fight: ArenaSession


func before_each() -> void:
	fight = ArenaSession.new(TestSwords.dawn(), Inventory.new(), FakeWalls.none())


func _swing() -> Swing:
	fight.tick(1.0, true)
	return fight.try_swing(Vector2.ZERO, Vector2.RIGHT)


func test_it_knows_nothing_before_it_has_seen_a_blow() -> void:
	_swing()
	fight.add_enemy(1, EnemyCatalog.find(EnemyCatalog.SCRIBE))
	assert_eq(fight.blows_written_by(1), [] as Array[Beam])


func test_it_writes_down_the_last_blow() -> void:
	fight.add_enemy(1, EnemyCatalog.find(EnemyCatalog.SCRIBE))
	_swing()
	var last := _swing()
	assert_eq(fight.blows_written_by(1), [last.main.beam] as Array[Beam])


func test_an_elite_writes_down_two() -> void:
	fight.add_enemy(1, EnemyCatalog.find(EnemyCatalog.ELITE_SCRIBE))
	_swing()
	var before := _swing()
	var last := _swing()
	assert_eq(fight.blows_written_by(1), [before.main.beam, last.main.beam] as Array[Beam])


func test_others_write_nothing() -> void:
	fight.add_enemy(1, EnemyCatalog.find(EnemyCatalog.RUNNER))
	_swing()
	assert_eq(fight.blows_written_by(1), [] as Array[Beam])
