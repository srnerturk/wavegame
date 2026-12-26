extends GutTest
## Where the floor has no railing, a blow in its direction sends enemies over it.

var edges: BrokenEdges


func before_each() -> void:
	# Six metres of the southern end of the floor.
	edges = BrokenEdges.new([BrokenEdges.Gap.new(Vector2(0, 8), Vector2.DOWN, 6.0)] as Array[BrokenEdges.Gap])


func test_any_blow_sends_whoever_stands_close_over_the_edge() -> void:
	assert_eq(edges.way_over(Vector2(1, 7), Vector2.DOWN, false), Vector2.DOWN)
	assert_eq(edges.way_over(Vector2(1, 7), Vector2(1, 1).normalized(), false), Vector2.DOWN, "straight out")


func test_from_further_away_only_a_throwing_blow_does() -> void:
	var place := Vector2(0, 8.0 - BrokenEdges.PUSH_REACH - 0.3)
	assert_eq(edges.way_over(place, Vector2.DOWN, false), Vector2.ZERO)
	assert_eq(edges.way_over(place, Vector2.DOWN, true), Vector2.DOWN)
	assert_eq(edges.way_over(Vector2(0, 4), Vector2.DOWN, true), Vector2.ZERO)


func test_a_blow_along_or_away_from_the_edge_does_not() -> void:
	assert_eq(edges.way_over(Vector2(0, 7), Vector2.RIGHT, true), Vector2.ZERO)
	assert_eq(edges.way_over(Vector2(0, 7), Vector2.UP, true), Vector2.ZERO)


func test_beside_the_gap_the_railing_holds() -> void:
	assert_eq(edges.way_over(Vector2(3.2, 7), Vector2.DOWN, true), Vector2.ZERO)


func test_a_floor_with_railings_all_around_has_none() -> void:
	assert_true(BrokenEdges.new([] as Array[BrokenEdges.Gap]).is_empty())
	assert_false(edges.is_empty())


## An open pit has gaps on every side, and people walk behind each of them.
func _pit() -> BrokenEdges:
	return BrokenEdges.new([
		BrokenEdges.Gap.new(Vector2(12, 0), Vector2.RIGHT, 6.0),
		BrokenEdges.Gap.new(Vector2(-3, 0), Vector2.RIGHT, 6.0),
		BrokenEdges.Gap.new(Vector2(3, 0), Vector2.LEFT, 6.0),
	] as Array[BrokenEdges.Gap])


func test_a_gap_is_no_way_out_for_whoever_stands_beyond_it() -> void:
	assert_eq(_pit().way_over(Vector2(4, 0), Vector2.RIGHT, true), Vector2.ZERO)
	assert_eq(_pit().way_over(Vector2(4, 0), Vector2.LEFT, true), Vector2.LEFT)


func test_whoever_falls_falls_over_the_nearest_gap_ahead() -> void:
	assert_almost_eq(_pit().distance_from(Vector2(-4, 0), Vector2.RIGHT), 1.0, 0.001)
	assert_almost_eq(_pit().distance_from(Vector2(4, 0), Vector2.RIGHT), 8.0, 0.001)
