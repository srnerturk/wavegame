extends GutTest
## Candles that stand in the dark until a blow of light touches them.

var candles: DarkCandles


func before_each() -> void:
	candles = DarkCandles.new([Vector2(2.0, 0.0), Vector2(0.0, 5.0), Vector2(-2.0, 0.0)])


func _blow(direction: Vector2, reach := 3.0) -> Swing:
	return Swing.single(ArcBeam.new(reach, 90.0, 10, false), Vector2.ZERO, direction)


func test_a_blow_lights_what_it_touches() -> void:
	assert_eq(candles.light(_blow(Vector2.RIGHT)), [0] as Array[int])


func test_order_does_not_matter() -> void:
	assert_eq(candles.light(_blow(Vector2.LEFT)), [2] as Array[int])
	assert_eq(candles.light(_blow(Vector2.RIGHT)), [0] as Array[int])


func test_a_burning_candle_is_not_lit_again() -> void:
	candles.light(_blow(Vector2.RIGHT))
	assert_eq(candles.light(_blow(Vector2.RIGHT)), [] as Array[int])


func test_the_edge_of_the_blow_is_enough() -> void:
	assert_eq(candles.light(_blow(Vector2.DOWN, 5.0 - DarkCandles.RADIUS + 0.01)), [1] as Array[int])
	assert_eq(DarkCandles.new([Vector2(0.0, 5.0)]).light(_blow(Vector2.DOWN)), [] as Array[int])


func test_only_a_burning_candle_shows_the_truth_around_it() -> void:
	var beside := Vector2(2.0, DarkCandles.LIGHT_RADIUS - 0.1)
	assert_false(candles.shine_on(beside))
	candles.light(_blow(Vector2.RIGHT))
	assert_true(candles.shine_on(beside))
	assert_false(candles.shine_on(Vector2(2.0, DarkCandles.LIGHT_RADIUS + 0.1)))
