extends GutTest

const READY := 0.4
const LOWEST_TIER := 0
const TOP_TIER := 3

var series: SwingSeries


func before_each() -> void:
	series = SwingSeries.new(TestSwords.dawn())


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
	series = SwingSeries.new(TestSwords.arc(200.0))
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


func test_a_line_grows_wider_not_longer() -> void:
	series = SwingSeries.new(TestSwords.spear())
	var beams: Array[Beam] = []
	for i in 3:
		beams.append(series.try_swing(TOP_TIER))
		series.tick(0.56)
	assert_almost_eq(beams[0].width, 1.3, 0.001)
	assert_almost_eq(beams[2].width, 1.95, 0.001)
	assert_eq(beams[2].reach, 9.0)
	assert_eq(beams[2].damage, 21)


func test_a_burst_grows_in_area() -> void:
	series = SwingSeries.new(TestSwords.hammer())
	var beams: Array[Beam] = []
	for i in 3:
		beams.append(series.try_swing(LOWEST_TIER))
		series.tick(1.0)
	assert_almost_eq(beams[0].reach, 3.5, 0.001)
	assert_almost_eq(beams[2].reach, 3.5 * sqrt(1.5), 0.001)
	assert_eq(beams[2].damage, 36)
	assert_true(beams[2].is_finisher, "a slow sword still reaches its finisher")


func test_a_slow_sword_allows_a_longer_pause() -> void:
	series = SwingSeries.new(TestSwords.hammer())
	for i in 2:
		series.try_swing(LOWEST_TIER)
		series.tick(1.0)
	series.tick(0.4)
	assert_false(series.try_swing(LOWEST_TIER).is_finisher)


func test_tells_which_blow_of_the_series_fell_last() -> void:
	var steps: Array[int] = []
	for i in 4:
		_swing()
		steps.append(series.last_step)
	assert_eq(steps, [0, 1, 2, 0] as Array[int])


func test_a_pause_begins_the_series_again() -> void:
	_swing()
	series.tick(SwingSeries.PATIENCE_SECONDS)
	_swing()
	assert_eq(series.last_step, 0)
