extends GutTest
## The second move of a weapon: light that leaves the blade and strikes whomever it passes.

const STEP := 0.05

var run: RunSession


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())


func _throw(walls: WallProbe = FakeWalls.none()) -> FlyingBeam:
	return FlyingBeam.new(ThrownLight.new(8.0, 2.0, 15), Vector2.ZERO, Vector2.RIGHT, walls)


func _target(id: int, x: float) -> ArenaSession.Target:
	run.add_enemy(id, EnemyCatalog.SHIELDBEARER)
	return ArenaSession.Target.new(id, Vector2(x, 0.0), 0.4, Vector2.RIGHT)


func test_it_strikes_everybody_on_its_way_once_and_in_turn() -> void:
	var targets: Array[ArenaSession.Target] = [_target(1, 2.0), _target(2, 7.0)]
	var flight := _throw()
	var struck: Array[int] = []
	while not flight.is_over:
		var report := run.strike(flight.advance(STEP), flight.unstruck(targets))
		flight.remember(report)
		for hit in report.hits:
			struck.append(hit.enemy_id)
	assert_eq(struck, [1, 2] as Array[int])


func test_it_flies_as_far_as_it_reaches() -> void:
	var flight := _throw()
	while not flight.is_over:
		flight.advance(STEP)
	assert_almost_eq(flight.place, Vector2(8.0, 0.0), Vector2.ONE * 0.001)


func test_a_wall_stops_it() -> void:
	var flight := _throw(FakeWalls.at(Vector2(3.0, 0.0), Vector2.LEFT))
	while not flight.is_over:
		flight.advance(STEP)
	assert_almost_eq(flight.place, Vector2(3.0, 0.0), Vector2.ONE * 0.001)


func test_it_neither_ends_a_series_nor_breaks_shields() -> void:
	var swing := _throw().advance(STEP)
	assert_eq(swing.kind, Swing.Kind.THROWN)
	assert_false(swing.breaks_shields)
	assert_false(swing.is_loud)


func test_the_run_throws_it_again_only_after_a_while() -> void:
	assert_not_null(run.try_throw(Vector2.ZERO, Vector2.RIGHT))
	assert_null(run.try_throw(Vector2.ZERO, Vector2.RIGHT))
	run.tick(RunSession.THROW_COOLDOWN_SECONDS / 2.0)
	assert_almost_eq(run.throw_ratio, 0.5, 0.001)
	run.tick(RunSession.THROW_COOLDOWN_SECONDS / 2.0)
	assert_not_null(run.try_throw(Vector2.ZERO, Vector2.RIGHT))


func test_a_weapon_without_one_throws_nothing() -> void:
	run = RunSession.new(TestSwords.spear(), FakeWalls.none(), ScriptedRandom.new())
	assert_false(run.can_throw)
	assert_null(run.try_throw(Vector2.ZERO, Vector2.RIGHT))
