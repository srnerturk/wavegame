extends GutTest

var dash: Dash


func before_each() -> void:
	dash = Dash.new()


func test_is_active_for_a_quarter_second() -> void:
	assert_false(dash.is_active)
	assert_true(dash.try_start())
	dash.tick(0.24)
	assert_true(dash.is_active)
	dash.tick(0.01)
	assert_false(dash.is_active)


func test_needs_one_and_a_half_seconds_to_return() -> void:
	dash.try_start()
	dash.tick(1.4)
	assert_false(dash.try_start())
	dash.tick(0.1)
	assert_true(dash.try_start())


func test_tells_how_far_it_has_returned() -> void:
	assert_eq(dash.ratio, 1.0)
	dash.try_start()
	assert_eq(dash.ratio, 0.0)
	dash.tick(0.75)
	assert_almost_eq(dash.ratio, 0.5, 0.001)
	dash.tick(5.0)
	assert_eq(dash.ratio, 1.0)


func test_a_shorter_cooldown_brings_it_back_sooner() -> void:
	dash.cooldown_seconds = 0.6
	dash.try_start()
	dash.tick(0.6)
	assert_true(dash.try_start())


func test_given_back_it_can_be_used_as_soon_as_it_has_ended() -> void:
	dash.try_start()
	dash.tick(0.1)
	dash.give_back()
	assert_eq(dash.ratio, 1.0)
	assert_true(dash.is_active, "the one under way goes on")
	assert_false(dash.try_start())
	dash.tick(0.2)
	assert_true(dash.try_start())
	dash.tick(0.3)
	assert_false(dash.try_start(), "only once")
