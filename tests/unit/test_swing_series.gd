extends GutTest

const READY := 0.4
const LOWEST_TIER := 0
const TOP_TIER := 3

var series: SwingSeries


func before_each() -> void:
	series = SwingSeries.new(Sword.new(4.0, 120.0, 10, 2.5))


func _swing(tier: int = LOWEST_TIER) -> Beam:
	var beam := series.try_swing(tier)
	series.tick(READY)
	return beam


func test_first_two_swings_are_plain() -> void:
	for i in 2:
		var beam := _swing()
		assert_almost_eq(beam.arc_degrees, 120.0, 0.001)
		assert_eq(beam.damage, 10)
		assert_eq(beam.reach, 4.0)
		assert_false(beam.is_finisher)


func test_third_swing_is_a_wider_stronger_finisher() -> void:
	_swing()
	_swing()
	var beam := _swing()
	assert_almost_eq(beam.arc_degrees, 180.0, 0.001)
	assert_eq(beam.damage, 15)
	assert_true(beam.is_finisher)


func test_fourth_swing_starts_the_series_again() -> void:
	for i in 3:
		_swing()
	assert_false(_swing().is_finisher)


func test_combo_tier_widens_the_beam() -> void:
	assert_almost_eq(_swing(TOP_TIER).arc_degrees, 156.0, 0.001)
	_swing(TOP_TIER)
	assert_almost_eq(_swing(TOP_TIER).arc_degrees, 234.0, 0.001)


func test_arc_never_exceeds_240_degrees() -> void:
	series = SwingSeries.new(Sword.new(4.0, 200.0, 10, 2.5))
	assert_almost_eq(_swing(TOP_TIER).arc_degrees, 240.0, 0.001)


func test_swinging_too_early_does_nothing() -> void:
	series.try_swing(LOWEST_TIER)
	series.tick(0.39)
	assert_null(series.try_swing(LOWEST_TIER))
	series.tick(0.01)
	assert_false(_swing().is_finisher, "second swing")
	assert_true(_swing().is_finisher, "third swing")


func test_a_pause_starts_the_series_again() -> void:
	_swing()
	_swing()
	series.tick(0.4)
	assert_false(_swing().is_finisher)
