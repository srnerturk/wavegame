extends GutTest
## The wind pushes whoever stands in it, and the swinging ball throws whoever it meets.

const SOUTH := Vector2.DOWN


func _body_in(kind: StringName, place: Vector2) -> Enemy:
	var prey := Node3D.new()
	prey.position = Vector3(40.0, 0.0, 0.0)
	add_child_autofree(prey)
	var enemy: Enemy = EnemySpawner.SCENES[kind].instantiate()
	enemy.prey = prey
	enemy.position = Ground.to_world(place)
	enemy.speed = 0.01
	add_child_autofree(enemy)
	enemy._emerging_seconds = Enemy.EMERGE_SECONDS
	return enemy


func _wind(closed := 0.05, warning := 0.05, blowing := 0.6) -> Wind:
	var wind: Wind = load("res://game/hazards/wind.tscn").instantiate()
	wind.area = Vector2(10, 10)
	wind.rotation.y = -SOUTH.angle()
	wind.closed_seconds = closed
	wind.warning_seconds = warning
	wind.open_seconds = blowing
	add_child_autofree(wind)
	return wind


func test_the_wind_carries_enemies_along_and_hurts_nobody() -> void:
	var enemy := _body_in(EnemyCatalog.HOLLOW_ARMOUR, Vector2.ZERO)
	var wind := _wind()
	watch_signals(wind)
	await wait_seconds(0.6)
	assert_gt(enemy.global_position.z, 0.6)
	assert_signal_not_emitted(wind, "enemies_struck")


func test_the_wind_pushes_the_knight_too_and_a_dash_beats_it() -> void:
	var player: Player = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(player)
	player.set_active(false)
	var wind := _wind()
	watch_signals(wind)
	await wait_seconds(0.5)
	assert_gt(player.global_position.z, 0.4)
	assert_signal_not_emitted(wind, "player_struck")
	assert_lt(Wind.SPEED, Player.SPEED, "one can walk against it")


func test_before_it_blows_nothing_moves() -> void:
	var enemy := _body_in(EnemyCatalog.HOLLOW_ARMOUR, Vector2.ZERO)
	_wind(0.05, 5.0)
	await wait_seconds(0.4)
	assert_almost_eq(enemy.global_position.z, 0.0, 0.1)


func test_the_wind_blows_enemies_through_a_gap() -> void:
	var gap := Parapet.new()
	gap.pieces = "~"
	gap.position = Vector3(0.0, 0.0, 1.0)
	gap.rotation.y = PI
	add_child_autofree(gap)
	var enemy := _body_in(EnemyCatalog.HOLLOW_ARMOUR, Vector2.ZERO)
	watch_signals(enemy)
	_wind(0.05, 0.05, 2.0)
	assert_true(await wait_for_signal(enemy.went_over, 1.5))


func test_the_ball_throws_whoever_it_meets_the_way_it_swings() -> void:
	var ball: SwingingBall = load("res://game/hazards/swinging_ball.tscn").instantiate()
	watch_signals(ball)
	add_child_autofree(ball)
	var enemy := _body_in(EnemyCatalog.HOLLOW_ARMOUR, Vector2(1.6, 0.0))
	assert_true(await wait_for_signal(ball.enemies_struck, SwingingBall.SECONDS_PER_SWING))
	assert_true(enemy.is_thrown)


func test_the_ball_comes_to_rest_when_the_room_is_won() -> void:
	var ball: SwingingBall = load("res://game/hazards/swinging_ball.tscn").instantiate()
	watch_signals(ball)
	add_child_autofree(ball)
	ball.shut_down()
	_body_in(EnemyCatalog.HOLLOW_ARMOUR, Vector2(1.6, 0.0))
	await wait_seconds(0.8)
	assert_signal_not_emitted(ball, "enemies_struck")


func test_the_ball_is_told_of_before_each_time_it_passes() -> void:
	var ball: SwingingBall = load("res://game/hazards/swinging_ball.tscn").instantiate()
	ball.set_physics_process(false)
	add_child_autofree(ball)
	watch_signals(ball)
	var half := SwingingBall.SECONDS_PER_SWING / 2.0
	ball._physics_process(half - SwingingBall.HEARD_AHEAD_SECONDS - 0.1)
	assert_signal_not_emitted(ball, "swooped")
	ball._physics_process(0.2)
	assert_signal_emit_count(ball, "swooped", 1)
	ball._physics_process(half)
	assert_signal_emit_count(ball, "swooped", 2)
	ball.shut_down()
	ball._physics_process(half)
	assert_signal_emit_count(ball, "swooped", 2)
