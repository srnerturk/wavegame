extends GutTest
## A jump that carries its bearer over whatever is in between.

var leap: Leap


func before_each() -> void:
	leap = Leap.new()


func test_it_goes_as_far_as_it_was_told() -> void:
	leap.start(Vector2.RIGHT, 5.0)
	var place := Vector2.ZERO
	while leap.is_active:
		place += leap.advance(0.05) * 0.05
	assert_almost_eq(place, Vector2(5.0, 0.0), Vector2.ONE * 0.01)


func test_it_rises_and_comes_down() -> void:
	leap.start(Vector2.RIGHT, 5.0)
	assert_eq(leap.height, 0.0)
	leap.advance(Leap.SECONDS / 2.0)
	assert_almost_eq(leap.height, Leap.HEIGHT, 0.01)
	leap.advance(Leap.SECONDS / 2.0)
	assert_eq(leap.height, 0.0)
	assert_false(leap.is_active)


func test_it_rests_until_it_starts() -> void:
	assert_false(leap.is_active)
	assert_eq(leap.advance(0.1), Vector2.ZERO)
