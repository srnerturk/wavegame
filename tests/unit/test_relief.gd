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


func test_knows_its_terraces_but_does_not_count_stairs() -> void:
	var terrace := Rect2(-5, -5, 10, 3)
	var relief := Relief.new([
		Relief.Rise.new(terrace, 1.6), Relief.Rise.new(Rect2(-5, -2, 2, 3), 1.6, Vector2.UP)])
	assert_eq(relief.terraces(), [terrace] as Array[Rect2])


func test_ice_lies_in_an_oval() -> void:
	var relief := Relief.new([], [Rect2(-4, -2, 8, 4)])
	assert_true(relief.is_icy(Vector2.ZERO))
	assert_true(relief.is_icy(Vector2(3.8, 0)))
	assert_false(relief.is_icy(Vector2(3.8, 1.8)), "the corner of its frame")
	assert_false(relief.is_icy(Vector2(0, 3)))
	assert_true(relief.is_flat, "ice is not height")
