extends GutTest
## Directions are seen from the body: x is ahead, y is to its right.


func test_running_ahead_keeps_the_legs_straight() -> void:
	var stride := Stride.towards(Vector2(1, 0))
	assert_almost_eq(stride.turn, 0.0, 0.001)
	assert_almost_eq(stride.pace, 1.0, 0.001)


func test_backing_away_plays_the_run_in_reverse() -> void:
	var stride := Stride.towards(Vector2(-1, 0))
	assert_almost_eq(stride.turn, 0.0, 0.001)
	assert_almost_eq(stride.pace, -1.0, 0.001)


func test_a_diagonal_turns_the_legs_towards_it() -> void:
	assert_almost_eq(Stride.towards(Vector2(1, 1)).turn, PI / 4.0, 0.001)
	var back := Stride.towards(Vector2(-1, 1))
	assert_almost_eq(back.turn, -PI / 4.0, 0.001)
	assert_lt(back.pace, 0.0)


func test_the_legs_never_turn_further_than_the_waist_allows() -> void:
	assert_almost_eq(absf(Stride.towards(Vector2(0, 1)).turn), Stride.MOST_TURN, 0.001)


func test_pace_follows_speed() -> void:
	assert_almost_eq(Stride.towards(Vector2(0.5, 0)).pace, 0.5, 0.001)
	assert_eq(Stride.towards(Vector2.ZERO).pace, 0.0)
