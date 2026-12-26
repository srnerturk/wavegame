extends GutTest
## The second move of every weapon, and what comes out of it.

var run: RunSession


func _begin(kind: SecondMove.Kind, reach := 7.0, width := 2.0) -> void:
	var move := SecondMove.new(kind, reach, width, 15, 2.0)
	run = RunSession.new(TestSwords.with_second_move(move), FakeWalls.none(), ScriptedRandom.new())


func _target(id: int, place: Vector2, kind := EnemyCatalog.EMBER_MAGE) -> ArenaSession.Target:
	run.add_enemy(id, kind)
	return ArenaSession.Target.new(id, place, 0.4, Vector2.LEFT)


func test_it_returns_only_after_a_while() -> void:
	_begin(SecondMove.Kind.THROW)
	assert_not_null(run.try_second_move(Vector2.ZERO, Vector2.RIGHT))
	assert_null(run.try_second_move(Vector2.ZERO, Vector2.RIGHT))
	run.tick(1.0)
	assert_almost_eq(run.second_move_ratio, 0.5, 0.001)
	run.tick(1.0)
	assert_not_null(run.try_second_move(Vector2.ZERO, Vector2.RIGHT))


func test_a_weapon_without_one_does_nothing() -> void:
	run = RunSession.new(TestSwords.spear(), FakeWalls.none(), ScriptedRandom.new())
	assert_null(run.second_move)
	assert_null(run.try_second_move(Vector2.ZERO, Vector2.RIGHT))


func test_a_throw_sends_one_light_ahead() -> void:
	_begin(SecondMove.Kind.THROW)
	var strike := run.try_second_move(Vector2.ZERO, Vector2.RIGHT)
	assert_eq(strike.flights.size(), 1)
	assert_eq(strike.flights[0].direction, Vector2.RIGHT)
	assert_null(strike.swing)


func test_a_fan_opens_evenly_around_the_aim() -> void:
	_begin(SecondMove.Kind.FAN)
	var strike := run.try_second_move(Vector2.ZERO, Vector2.RIGHT)
	assert_eq(strike.flights.size(), SecondStrike.FAN_BLADES)
	assert_almost_eq(strike.flights[2].direction, Vector2.RIGHT, Vector2.ONE * 0.001)
	assert_almost_eq(strike.flights[0].direction.angle(), -strike.flights[4].direction.angle(), 0.001)
	assert_almost_eq(rad_to_deg(strike.flights[4].direction.angle()), SecondStrike.FAN_DEGREES * 2.0, 0.01)


func test_a_leap_strikes_all_around_where_it_lands() -> void:
	_begin(SecondMove.Kind.LEAP, 6.0, 2.5)
	var strike := run.try_second_move(Vector2.ZERO, Vector2.RIGHT)
	assert_null(strike.swing, "not before it lands")
	var landing := strike.landing(Vector2(5.0, 0.0))
	var targets: Array[ArenaSession.Target] = [_target(1, Vector2(7.0, 0.0)), _target(2, Vector2(3.0, 0.0)), _target(3, Vector2.ZERO)]
	var report := run.strike(landing, targets)
	assert_eq(report.hits.size(), 2)
	assert_true(report.throws_back)


func test_a_pull_draws_in_whoever_it_strikes() -> void:
	_begin(SecondMove.Kind.PULL, 7.0, 1.6)
	var swing := run.try_second_move(Vector2.ZERO, Vector2.RIGHT).swing
	var targets: Array[ArenaSession.Target] = [_target(1, Vector2(6.0, 0.0)), _target(2, Vector2(6.0, 3.0))]
	var report := run.strike(swing, targets)
	assert_eq(report.hits.size(), 1)
	assert_true(report.pulls)
	assert_false(report.throws_back)


func test_only_heavy_blows_throw_back() -> void:
	_begin(SecondMove.Kind.THROW)
	var none: Array[ArenaSession.Target] = []
	assert_false(run.strike(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT), none).throws_back, "the first of a series")
	run.dash_began()
	assert_true(run.strike(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT), none).throws_back, "out of a dash")
	for i in 2:
		run.tick(0.4)
		assert_false(run.strike(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT), none).throws_back)
	run.tick(0.4)
	assert_true(run.strike(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT), none).throws_back, "the finisher")


func test_a_crash_hurts() -> void:
	_begin(SecondMove.Kind.THROW)
	run.add_enemy(1, EnemyCatalog.SHIELDBEARER)
	var report := run.crash_struck(1)
	assert_eq(report.hits[0].damage, RunSession.CRASH_DAMAGE)
	assert_false(report.throws_back, "one crash never leads to the next")
