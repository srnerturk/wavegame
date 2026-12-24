extends GutTest
## A yard, a terrace north of it, and stairs that climb north to it.

const HEIGHT := 1.6

var relief: Relief


func before_each() -> void:
	relief = Relief.new([
		Relief.Rise.new(Rect2(-15, -10, 30, 7), HEIGHT),
		Relief.Rise.new(Rect2(11, -3, 4, 4), HEIGHT, Vector2.UP),
	])


func test_ground_without_rises_is_flat() -> void:
	assert_true(Relief.new().is_flat)
	assert_eq(Relief.new().height_at(Vector2(3, 4)), 0.0)


func test_a_terrace_is_equally_high_everywhere() -> void:
	assert_false(relief.is_flat)
	assert_eq(relief.height_at(Vector2(0, -3.1)), HEIGHT)
	assert_eq(relief.height_at(Vector2(-14, -9)), HEIGHT)
	assert_eq(relief.height_at(Vector2(0, 2)), 0.0)


func test_stairs_climb_evenly_from_the_yard_to_the_terrace() -> void:
	assert_almost_eq(relief.height_at(Vector2(13, 0.999)), 0.0, 0.01)
	assert_almost_eq(relief.height_at(Vector2(13, -1)), HEIGHT / 2.0, 0.01)
	assert_almost_eq(relief.height_at(Vector2(13, -2.999)), HEIGHT, 0.01)


func test_puts_a_place_of_the_plane_on_the_ground() -> void:
	assert_eq(relief.on_ground(Vector2(0, -5), 0.5), Vector3(0, HEIGHT + 0.5, -5))
