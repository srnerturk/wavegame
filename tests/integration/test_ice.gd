extends GutTest
## Ice carries everybody on: the player, whoever chases them, and whoever is pushed.

const FRAMES := 40

var icy := Relief.new([], [Rect2(-50, -50, 100, 100)])
var prey: Node3D


func before_each() -> void:
	prey = Node3D.new()
	prey.position = Vector3(30, 0, 0)
	add_child_autofree(prey)
	var camera := Camera3D.new()
	add_child_autofree(camera)
	camera.make_current()


func _player(relief: Relief) -> Player:
	var player: Player = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(player)
	player.set_physics_process(false)
	player.relief = relief
	return player


func _runner(relief: Relief) -> Enemy:
	var enemy: Enemy = load("res://game/enemies/runner.tscn").instantiate()
	enemy.prey = prey
	enemy.relief = relief
	add_child_autofree(enemy)
	return enemy


func test_the_player_glides_on_after_letting_go() -> void:
	for relief: Relief in [icy, Relief.new()]:
		var player := _player(relief)
		for i in FRAMES:
			player._move(Vector2.RIGHT, 1.0 / 60.0)
		var from := player.global_position.x
		for i in FRAMES:
			player._move(Vector2.ZERO, 1.0 / 60.0)
		var glided := player.global_position.x - from
		if relief == icy:
			assert_gt(glided, 0.8)
		else:
			assert_almost_eq(glided, 0.0, 0.01)


func test_a_dash_stops_the_glide() -> void:
	var player := _player(icy)
	player._drift = Vector2(6, 0)
	player._dash.try_start()
	player._dash_direction = Vector2.UP
	player._move(Vector2.ZERO, 1.0 / 60.0)
	assert_eq(player._drift, Vector2.ZERO)
	assert_almost_eq(player.velocity.x, 0.0, 0.01)


func test_a_push_carries_an_enemy_much_farther_on_ice() -> void:
	var ways := []
	for relief: Relief in [icy, Relief.new()]:
		prey.position = Vector3(0.5, 0, 0)
		var enemy := _runner(relief)
		await wait_seconds(Enemy.EMERGE_SECONDS + 0.1)
		enemy.freeze(3.0)
		var from := enemy.global_position.z
		enemy.knock_back(Vector2.DOWN)
		await wait_seconds(1.2)
		ways.append(enemy.global_position.z - from)
	assert_almost_eq(ways[1], Enemy.KNOCKBACK_DISTANCE, 0.1)
	assert_gt(ways[0], ways[1] + 1.0)


func test_an_enemy_that_winds_up_glides_on() -> void:
	var enemy := _runner(icy)
	await wait_seconds(1.3)
	prey.position = enemy.global_position + Vector3(1.0, 0, 0)
	await wait_for_signal(enemy.attack_started, 1.0)
	var from := enemy.global_position.x
	await wait_physics_frames(15)
	assert_gt(enemy.global_position.x - from, 0.4)
