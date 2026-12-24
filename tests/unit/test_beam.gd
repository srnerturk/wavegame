extends GutTest

const ORIGIN := Vector2.ZERO
const FORWARD := Vector2.RIGHT
const RADIUS := 0.4

var beam: Beam


func before_each() -> void:
	beam = Beam.new(4.0, 120.0, 10, false)


func _covers(target: Vector2) -> bool:
	return beam.covers(ORIGIN, FORWARD, target, RADIUS)


func test_covers_a_target_in_front_within_reach() -> void:
	assert_true(_covers(Vector2(3, 0)))


func test_misses_a_target_behind() -> void:
	assert_false(_covers(Vector2(-3, 0)))


func test_misses_a_target_out_of_reach() -> void:
	assert_false(_covers(Vector2(4.5, 0)))


func test_covers_a_target_whose_body_touches_the_reach() -> void:
	assert_true(_covers(Vector2(4.3, 0)))


func test_covers_a_target_whose_body_touches_the_arc_edge() -> void:
	assert_true(_covers(Vector2.from_angle(deg_to_rad(65)) * 3.0))
	assert_false(_covers(Vector2.from_angle(deg_to_rad(75)) * 3.0))


func test_covers_a_target_standing_on_the_origin() -> void:
	assert_true(_covers(ORIGIN))


func test_direction_length_does_not_matter() -> void:
	assert_true(beam.covers(ORIGIN, Vector2(0, 7), Vector2(0, 3), RADIUS))
