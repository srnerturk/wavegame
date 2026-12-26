extends GutTest
## The second move of a weapon: light that leaves the blade and strikes whomever it passes.

const STEP := 0.05

var run: RunSession


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())


func _throw(walls: WallProbe = FakeWalls.none()) -> FlyingBeam:
	return FlyingBeam.new(SecondMove.new(SecondMove.Kind.THROW, 8.0, 2.0, 15, 2.5), Vector2.ZERO, Vector2.RIGHT, walls)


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


func _spear(walls: WallProbe = FakeWalls.none()) -> FlyingBeam:
	var move := SecondMove.new(SecondMove.Kind.RECALL, 8.0, 1.0, 15, 4.0)
	return FlyingBeam.new(move, Vector2.ZERO, Vector2.RIGHT, walls)


func _fly_until_stuck(flight: FlyingBeam) -> void:
	while not flight.is_stuck:
		flight.advance(STEP)


func test_a_spear_stays_where_it_ends() -> void:
	var flight := _spear()
	_fly_until_stuck(flight)
	assert_false(flight.is_over)
	assert_null(flight.advance(STEP), "it strikes nobody while it waits")
	assert_almost_eq(flight.place, Vector2(8.0, 0.0), Vector2.ONE * 0.001)


func test_a_recalled_spear_comes_to_the_hand_and_strikes_everybody_again() -> void:
	var targets: Array[ArenaSession.Target] = [_target(1, 4.0)]
	var flight := _spear()
	var hits := 0
	while not flight.is_stuck:
		var report := run.strike(flight.advance(STEP), flight.unstruck(targets))
		flight.remember(report)
		hits += report.hits.size()
	assert_eq(hits, 1)
	flight.recall()
	var hand := Vector2(-1.0, 0.0)
	while not flight.is_over:
		var report := run.strike(flight.advance(STEP, hand), flight.unstruck(targets))
		flight.remember(report)
		hits += report.hits.size()
	assert_eq(hits, 2)
	assert_almost_eq(flight.place, hand, Vector2.ONE * 0.001)


func test_a_forgotten_spear_comes_back_by_itself() -> void:
	var flight := _spear()
	_fly_until_stuck(flight)
	for i in roundi(FlyingBeam.PATIENCE_SECONDS / STEP) + 1:
		flight.advance(STEP)
	assert_false(flight.is_stuck)


func test_only_a_stuck_spear_can_be_recalled() -> void:
	var flight := _spear()
	flight.advance(STEP)
	flight.recall()
	flight.advance(STEP)
	assert_gt(flight.place.x, STEP * FlyingBeam.METRES_PER_SECOND, "it flies on")
