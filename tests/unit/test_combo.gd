extends GutTest

var combo: Combo


func before_each() -> void:
	combo = Combo.new()


func _kill(times: int) -> void:
	for i in times:
		combo.register_kill()


func test_starts_at_x1_and_lowest_tier() -> void:
	assert_eq(combo.multiplier, 1)
	assert_eq(combo.tier, 0)


func test_every_fifth_kill_raises_the_multiplier() -> void:
	_kill(4)
	assert_eq(combo.multiplier, 1)
	_kill(1)
	assert_eq(combo.multiplier, 2)


func test_multiplier_peaks_at_x10() -> void:
	_kill(45)
	assert_eq(combo.multiplier, 10)
	_kill(5)
	assert_eq(combo.multiplier, 10)


func test_tier_follows_the_multiplier(
	params: Array = use_parameters([[2, 0], [3, 1], [5, 1], [6, 2], [9, 2], [10, 3]])
) -> void:
	_kill((params[0] - 1) * 5)
	assert_eq(combo.multiplier, params[0])
	assert_eq(combo.tier, params[1])


func test_breaking_resets_multiplier_and_kill_progress() -> void:
	_kill(14)
	combo.break_combo()
	assert_eq(combo.multiplier, 1)
	_kill(4)
	assert_eq(combo.multiplier, 1)


func test_loses_one_level_for_every_four_idle_seconds() -> void:
	_kill(10)
	combo.tick(3.9)
	assert_eq(combo.multiplier, 3)
	combo.tick(0.1)
	assert_eq(combo.multiplier, 2)
	combo.tick(4.0)
	assert_eq(combo.multiplier, 1)
	combo.tick(4.0)
	assert_eq(combo.multiplier, 1)


func test_a_hit_restarts_the_idle_countdown() -> void:
	_kill(5)
	combo.tick(3.9)
	combo.register_hit()
	combo.tick(3.9)
	assert_eq(combo.multiplier, 2)


func test_a_kill_restarts_the_idle_countdown() -> void:
	_kill(5)
	combo.tick(3.9)
	combo.register_kill()
	combo.tick(3.9)
	assert_eq(combo.multiplier, 2)


func test_losing_a_level_clears_kill_progress() -> void:
	_kill(14)
	combo.tick(4.0)
	assert_eq(combo.multiplier, 2)
	_kill(4)
	assert_eq(combo.multiplier, 2)
	_kill(1)
	assert_eq(combo.multiplier, 3)


func test_reports_the_remaining_share_of_the_idle_countdown() -> void:
	_kill(5)
	combo.tick(1.0)
	assert_almost_eq(combo.time_left_ratio, 0.75, 0.001)
