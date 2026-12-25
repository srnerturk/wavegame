extends GutTest
## The knight looks where it runs, turns for a blow, and strikes the enemy that was meant.

const STEP := 1.0 / 60.0

var player: Player


func before_each() -> void:
	var camera := Camera3D.new()
	camera.current = true
	camera.position = Vector3(0.0, 10.0, 10.0)
	camera.rotation_degrees.x = -45.0
	add_child_autofree(camera)
	player = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(player)
	player.equip(Run.SWORDS[0])
	player.set_physics_process(false)
	# A resting gamepad: the aim stays where the test puts it.
	player._aims_with_mouse = false


func after_each() -> void:
	Input.action_release("move_right")


## It aims away from where it runs.
func _run_right(seconds: float) -> void:
	Input.action_press("move_right")
	for tick in roundi(seconds / STEP):
		player.aim = Vector2.LEFT
		player._look(Vector2.RIGHT, STEP)
		player._sway.tick(STEP, Vector2.ZERO, player.look.angle())


func _assert_looks(direction: Vector2) -> void:
	assert_almost_eq(Vector2.from_angle(player._sway.facing), direction, Vector2.ONE * 0.05)


func test_it_looks_where_it_runs() -> void:
	_run_right(0.5)
	_assert_looks(Vector2.RIGHT)


func test_it_turns_for_a_blow_and_back_again() -> void:
	_run_right(0.5)
	player.play_swing(0, 4.0, Vector2.LEFT)
	_run_right(0.1)
	_assert_looks(Vector2.LEFT)
	_run_right(Player.TURNED_SECONDS + 0.4)
	_assert_looks(Vector2.RIGHT)


func test_it_turns_for_a_spell() -> void:
	_run_right(0.5)
	player.play_cast(Spell.ICE_WAVE)
	_run_right(0.1)
	_assert_looks(Vector2.LEFT)


func test_a_dash_turns_it() -> void:
	player._turn_to(Vector2.DOWN)
	_run_right(0.2)
	_assert_looks(Vector2.DOWN)


func test_it_keeps_looking_there_when_it_stops() -> void:
	_run_right(0.5)
	player.aim = Vector2.LEFT
	player._look(Vector2.ZERO, STEP)
	assert_eq(player.look, Vector2.RIGHT)


func test_a_special_is_aimed_with_the_whole_body() -> void:
	player.is_protected = true
	_run_right(0.5)
	_assert_looks(Vector2.LEFT)


func test_a_blow_bends_towards_the_enemy_that_was_meant() -> void:
	player.aim = Vector2.RIGHT
	var beside: Array[Vector2] = [Vector2.from_angle(0.2) * 2.0]
	assert_almost_eq(player.aim_blow(beside), Vector2.from_angle(0.2), Vector2.ONE * 0.001)


func test_pointing_at_a_body_means_that_body() -> void:
	var body := Vector3(3.0, Player.CHEST_HEIGHT, 0.0)
	var pointed := get_viewport().get_camera_3d().unproject_position(body)
	assert_almost_eq(player._offset_at(pointed), Vector2(3.0, 0.0), Vector2.ONE * 0.05)
