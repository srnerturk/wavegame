extends GutTest
## Every blow carries the knight a little towards what it strikes.

const STEP := 1.0 / 60.0


func _travel(lunge: Lunge) -> float:
	var way := 0.0
	for i in 60:
		way += lunge.advance(STEP).length() * STEP
	return way


func _enemies(places: Array[Vector2] = []) -> Array[Vector2]:
	return places


func test_it_covers_its_way_and_stops() -> void:
	var lunge := Lunge.new()
	lunge.start(Vector2.RIGHT, 0.8, Vector2.ZERO, _enemies())
	assert_almost_eq(_travel(lunge), 0.8, 0.02)
	assert_eq(lunge.advance(STEP), Vector2.ZERO)


func test_it_does_not_run_into_an_enemy() -> void:
	var lunge := Lunge.new()
	lunge.start(Vector2.RIGHT, 0.8, Vector2.ZERO, _enemies([Vector2(Lunge.ARM_LENGTH + 0.3, 0.1)]))
	assert_almost_eq(_travel(lunge), 0.3, 0.02)
	lunge.start(Vector2.RIGHT, 0.8, Vector2.ZERO, _enemies([Vector2(0.6, 0.0)]))
	assert_eq(_travel(lunge), 0.0)


func test_enemies_beside_and_behind_do_not_hold_it_back() -> void:
	var lunge := Lunge.new()
	lunge.start(Vector2.RIGHT, 0.8, Vector2.ZERO, _enemies([Vector2(0.5, 3.0), Vector2(-1.0, 0.0)]))
	assert_almost_eq(_travel(lunge), 0.8, 0.02)


func test_who_backs_away_is_not_dragged_ahead() -> void:
	var lunge := Lunge.new()
	lunge.start(Vector2.RIGHT, 0.8, Vector2.LEFT, _enemies())
	assert_eq(_travel(lunge), 0.0)


func test_running_is_slower_only_while_it_strikes() -> void:
	var lunge := Lunge.new()
	assert_eq(lunge.run_share, 1.0)
	lunge.start(Vector2.RIGHT, 0.4, Vector2.ZERO, _enemies())
	assert_eq(lunge.run_share, Lunge.SLOWED_SHARE)
	for i in 12:
		lunge.advance(STEP)
	assert_eq(lunge.run_share, 1.0)


func test_a_dash_ends_it() -> void:
	var lunge := Lunge.new()
	lunge.start(Vector2.RIGHT, 0.8, Vector2.ZERO, _enemies())
	lunge.stop()
	assert_eq(_travel(lunge), 0.0)
	assert_eq(lunge.run_share, 1.0)


func test_a_light_weapon_slows_the_knight_less() -> void:
	var lunge := Lunge.new()
	lunge.start(Vector2.RIGHT, 0.0, Vector2.ZERO, _enemies(), 0.9)
	lunge.advance(STEP)
	assert_eq(lunge.run_share, 0.9)
