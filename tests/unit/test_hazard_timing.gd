extends GutTest

const Phase := HazardCycle.Phase


func test_goes_through_closed_warning_and_open_forever() -> void:
	var cycle := HazardCycle.new(0.7, 1.0, 2.0)
	for lap in 2:
		assert_eq(cycle.phase, Phase.CLOSED)
		cycle.tick(1.9)
		assert_eq(cycle.phase, Phase.CLOSED)
		cycle.tick(0.1)
		assert_eq(cycle.phase, Phase.WARNING)
		cycle.tick(0.7)
		assert_eq(cycle.phase, Phase.OPEN)
		cycle.tick(1.0)


func test_strikes_each_target_once_per_opening() -> void:
	var cycle := HazardCycle.new(0.5, 1.0, 1.0)
	assert_false(cycle.try_strike(1), "closed")
	cycle.tick(1.5)
	assert_true(cycle.try_strike(1))
	assert_false(cycle.try_strike(1))
	assert_true(cycle.try_strike(2))
	cycle.tick(2.5)
	assert_true(cycle.try_strike(1))


func test_a_cooldown_spares_a_struck_target_for_a_while() -> void:
	var cooldown := StrikeCooldown.new(1.0)
	assert_true(cooldown.try_strike(1))
	cooldown.tick(0.9)
	assert_false(cooldown.try_strike(1))
	assert_true(cooldown.try_strike(2))
	cooldown.tick(0.1)
	assert_true(cooldown.try_strike(1))
