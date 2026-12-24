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


func test_can_start_again_one_second_after_the_last_start() -> void:
	dash.try_start()
	dash.tick(0.9)
	assert_false(dash.try_start())
	dash.tick(0.1)
	assert_true(dash.try_start())


func test_a_shorter_cooldown_brings_it_back_sooner() -> void:
	dash.cooldown_seconds = 0.6
	dash.try_start()
	dash.tick(0.6)
	assert_true(dash.try_start())
