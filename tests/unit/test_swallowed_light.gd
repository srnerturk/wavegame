extends GutTest
## The Shadow Sage drinks the light of the candles. It has to be taken back, candle by candle.

var candles: DarkCandles
var light: SwallowedLight


func before_each() -> void:
	candles = DarkCandles.new([Vector2.ZERO, Vector2(10.0, 0.0), Vector2(20.0, 0.0)])
	candles.light_all()
	light = SwallowedLight.new(candles)


func _strike(index: int) -> void:
	light.strike(Swing.single(BurstBeam.new(1.0, 10), Vector2(index * 10.0, 0.0), Vector2.RIGHT))


func _drink() -> void:
	light.tick(SwallowedLight.DRAWING_SECONDS)


func test_he_drinks_every_flame_that_nobody_saves() -> void:
	assert_eq(light.state, SwallowedLight.State.DRAWING)
	assert_true(candles.is_lit(0))
	_strike(1)
	_drink()
	assert_eq(light.state, SwallowedLight.State.HELD)
	assert_false(candles.is_lit(0))
	assert_true(candles.is_lit(1))
	assert_almost_eq(light.share, 2.0 / 3.0, 0.001)


func test_nothing_harms_him_until_the_light_bursts_out() -> void:
	assert_true(light.protects)
	_drink()
	for index in 3:
		assert_true(light.protects)
		_strike(index)
	light.tick(0.01)
	assert_eq(light.state, SwallowedLight.State.OPEN)
	assert_false(light.protects)
	assert_eq(light.share, 0.0)


func test_whoever_saves_all_opens_him_at_once() -> void:
	for index in 3:
		_strike(index)
	_drink()
	assert_eq(light.state, SwallowedLight.State.OPEN)


func test_he_gets_up_again_after_a_while() -> void:
	_drink()
	for index in 3:
		_strike(index)
	light.tick(0.01)
	light.tick(SwallowedLight.OPEN_SECONDS)
	assert_eq(light.state, SwallowedLight.State.OVER)


func test_who_takes_too_long_loses_the_chance() -> void:
	_drink()
	light.tick(SwallowedLight.HELD_SECONDS)
	assert_eq(light.state, SwallowedLight.State.OVER)
	assert_true(candles.is_lit(0))
	assert_false(light.protects)


func test_a_candle_can_be_snuffed_again() -> void:
	_drink()
	_strike(0)
	candles.go_out(0)
	assert_almost_eq(light.share, 1.0, 0.001)


func test_the_boss_cannot_be_harmed_meanwhile() -> void:
	var run := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	run.add_enemy(1, EnemyCatalog.SHADOW_SAGE)
	run.tick(BossStages.CHANGE_SECONDS)
	assert_false(run.hazard_struck([1]).hits[0].blocked)
	run.swallow_light(candles)
	assert_true(run.hazard_struck([1]).hits[0].blocked)
	run.tick(SwallowedLight.DRAWING_SECONDS)
	run.tick(SwallowedLight.HELD_SECONDS)
	assert_false(run.hazard_struck([1]).hits[0].blocked)


func test_a_run_lights_the_candles_a_blow_touches() -> void:
	var run := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	run.add_enemy(1, EnemyCatalog.SHADOW_SAGE)
	run.swallow_light(candles)
	run.strike(Swing.single(BurstBeam.new(1.0, 10), Vector2.ZERO, Vector2.RIGHT), [])
	run.tick(SwallowedLight.DRAWING_SECONDS)
	assert_true(candles.is_lit(0))
	assert_false(candles.is_lit(1))


func test_a_false_candle_costs_a_flame() -> void:
	_drink()
	light.trap = Vector2(5.0, 0.0)
	_strike(0)
	assert_true(candles.is_lit(0))
	light.strike(Swing.single(BurstBeam.new(1.0, 10), light.trap, Vector2.RIGHT))
	assert_false(candles.is_lit(0))
	assert_eq(light.trap, SwallowedLight.NOWHERE, "it fools only once")
