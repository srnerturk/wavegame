extends GutTest

const ORIGIN := Vector2.ZERO
const FORWARD := Vector2.RIGHT
const RADIUS := 0.4

var beam: Beam


func before_each() -> void:
	beam = ArcBeam.new(4.0, 120.0, 10, false)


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


func test_a_line_covers_what_its_width_touches() -> void:
	var line := LineBeam.new(9.0, 1.0, 14)
	assert_true(line.covers(ORIGIN, FORWARD, Vector2(8.9, 0), RADIUS))
	assert_true(line.covers(ORIGIN, FORWARD, Vector2(5, 0.85), RADIUS))
	assert_false(line.covers(ORIGIN, FORWARD, Vector2(5, 0.95), RADIUS))
	assert_false(line.covers(ORIGIN, FORWARD, Vector2(9.5, 0), RADIUS))
	assert_false(line.covers(ORIGIN, FORWARD, Vector2(-1, 0), RADIUS))
	assert_true(line.covers(ORIGIN, FORWARD, ORIGIN, RADIUS))


func test_a_burst_covers_every_side() -> void:
	var burst := BurstBeam.new(3.5, 24)
	assert_true(burst.covers(ORIGIN, FORWARD, Vector2(-3.8, 0), RADIUS))
	assert_false(burst.covers(ORIGIN, FORWARD, Vector2(0, 4), RADIUS))


func test_a_ring_spares_its_middle() -> void:
	var ring := RingBeam.new(3.5, 5.0, 12)
	assert_false(ring.covers(ORIGIN, FORWARD, Vector2(2, 0), RADIUS))
	assert_true(ring.covers(ORIGIN, FORWARD, Vector2(0, 4), RADIUS))
	assert_false(ring.covers(ORIGIN, FORWARD, Vector2(5.5, 0), RADIUS))


func test_a_wider_burst_covers_that_much_more_ground() -> void:
	var wider := BurstBeam.new(4.0, 10).widened(2.25)
	assert_almost_eq(wider.reach, 6.0, 0.001)
	assert_almost_eq(BurstBeam.new(4.0, 10).lengthened(1.5).reach, 6.0, 0.001)
