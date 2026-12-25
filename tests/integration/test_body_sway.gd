extends GutTest
## A body has weight: it leans into a start, against a stop, and turns quickly but not at once.

const FRAME := 1.0 / 60.0

var sway: BodySway


func before_each() -> void:
	sway = BodySway.new()


func _move(velocity: Vector2, seconds: float, aim := 0.0) -> void:
	for i in roundi(seconds / FRAME):
		sway.tick(FRAME, velocity, aim)


func test_leans_ahead_when_it_starts() -> void:
	_move(Vector2(Player.SPEED, 0.0), 0.1)
	assert_gt(sway.lean.x, deg_to_rad(3.0))


func test_leans_back_when_it_stops() -> void:
	_move(Vector2(Player.SPEED, 0.0), 1.5)
	assert_almost_eq(sway.lean.x, 0.0, deg_to_rad(1.0), "a steady run does not lean")
	_move(Vector2.ZERO, 0.1)
	assert_lt(sway.lean.x, deg_to_rad(-3.0))


func test_leans_into_a_turn() -> void:
	_move(Vector2(Player.SPEED, 0.0), 1.0)
	_move(Vector2(0.0, Player.SPEED), 0.1)
	assert_gt(sway.lean.y, deg_to_rad(3.0))


func test_never_falls_over() -> void:
	_move(Vector2(Player.DASH_SPEED, 0.0), 0.2)
	assert_lte(sway.lean.length(), BodySway.MOST_LEAN * 1.3)


func test_turns_quickly_but_not_at_once() -> void:
	_move(Vector2.ZERO, FRAME, PI / 2.0)
	assert_between(sway.facing, 0.1, 1.2)
	_move(Vector2.ZERO, 0.3, PI / 2.0)
	assert_almost_eq(sway.facing, PI / 2.0, 0.05)


func test_takes_the_short_way_around() -> void:
	sway.face(deg_to_rad(170.0))
	_move(Vector2.ZERO, FRAME, deg_to_rad(-170.0))
	assert_gt(absf(sway.facing), deg_to_rad(169.0))


## The blade has to cut where the beam does.
func test_a_blow_turns_it_almost_at_once() -> void:
	sway.hurry()
	_move(Vector2.ZERO, 0.05, PI / 2.0)
	assert_almost_eq(sway.facing, PI / 2.0, 0.15)


## It slides to a halt while its place in the rules has already stopped.
func test_glides_the_last_bit_of_a_dash() -> void:
	_move(Vector2(Player.DASH_SPEED, 0.0), Dash.ACTIVE_SECONDS)
	assert_between(sway.behind.x, -0.4, -0.15)
	assert_eq(sway.behind.y, 0.0)
	_move(Vector2.ZERO, 0.05)
	assert_lt(sway.behind.x, -0.1, "still on its way")
	_move(Vector2.ZERO, 0.4)
	assert_almost_eq(sway.behind.x, 0.0, 0.02)


func test_a_run_keeps_it_in_its_place() -> void:
	_move(Vector2(Player.SPEED, 0.0), 1.0)
	assert_eq(sway.behind, Vector2.ZERO)
