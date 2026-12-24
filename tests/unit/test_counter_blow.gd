extends GutTest
## A dash at the very last moment earns one mighty blow.

var run: RunSession
var _next_id := 0


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())


func _strike(distance: float = 1.0) -> StrikeReport:
	_next_id += 1
	run.add_enemy(_next_id, EnemyCatalog.SHIELDBEARER)
	var target := ArenaSession.Target.new(_next_id, Vector2(distance, 0), 0.4, Vector2.RIGHT)
	return run.strike(
		Swing.single(ArcBeam.new(4.0, 120.0, 10, false), Vector2.ZERO, Vector2.RIGHT), [target])


func test_the_next_blow_is_twice_as_strong_and_only_that_one() -> void:
	run.dodge_perfectly()
	assert_true(run.is_counter_ready)
	assert_eq(_strike().hits[0].damage, 20)
	assert_false(run.is_counter_ready)
	assert_eq(_strike().hits[0].damage, 10)


func test_a_blow_into_the_air_does_not_waste_it() -> void:
	run.dodge_perfectly()
	_strike(50.0)
	assert_true(run.is_counter_ready)


func test_it_fades_when_it_is_not_used() -> void:
	run.dodge_perfectly()
	run.tick(CounterBlow.SECONDS - 0.1)
	assert_true(run.is_counter_ready)
	run.tick(0.2)
	assert_false(run.is_counter_ready)
	assert_eq(_strike().hits[0].damage, 10)
