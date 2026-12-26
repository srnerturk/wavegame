extends GutTest
## Six weapons, six ways to land: how long the world holds its breath, how hard it shakes, who is thrown back.

const DAWN := 0
const HAMMER := 2
const DAGGERS := 3
const PISTOL := 5

var run: Run


func after_each() -> void:
	Run._sword = null
	Engine.time_scale = 1.0


func _take_up(weapon: int) -> void:
	Run._sword = Run.SWORDS[weapon]
	run = load("res://game/run/run.tscn").instantiate()
	run.fortune = ScriptedRandom.new([99])
	add_child_autofree(run)
	run._player._aims_with_mouse = false
	run._player.aim = Vector2.RIGHT
	await wait_physics_frames(2)


func _enemy_at(offset: Vector2) -> Enemy:
	var enemy: Enemy = EnemySpawner.SCENES[EnemyCatalog.BLIND_LIBRARIAN].instantiate()
	enemy.prey = run._player
	enemy.relief = run._room.relief
	enemy.position = run._player.global_position + Ground.to_world(offset)
	run.add_child(enemy)
	run._on_enemy_spawned(enemy, EnemyCatalog.BLIND_LIBRARIAN)
	enemy.set_physics_process(false)
	return enemy


func _frozen_msec() -> int:
	return run._time._frozen_until_msec - Time.get_ticks_msec()


func _shown(kind: String) -> int:
	return run.get_children().filter(func(node: Node) -> bool:
		return node.get_script() and (node.get_script() as Script).get_global_name() == kind).size()


func test_the_heavier_the_weapon_the_longer_the_world_stands_still(
	weapon: Array = use_parameters([[DAGGERS, 0, 35], [DAWN, 36, 50], [HAMMER, 65, 100], [PISTOL, 0, 35]])
) -> void:
	await _take_up(weapon[0])
	_enemy_at(Vector2(2.0, 0.0))
	run._on_slash_requested()
	assert_between(_frozen_msec(), int(weapon[1]), int(weapon[2]))


func test_a_crowd_does_not_hold_the_world_longer_than_one() -> void:
	await _take_up(HAMMER)
	for i in 6:
		_enemy_at(Vector2.from_angle(i) * 2.0)
	run._on_slash_requested()
	assert_lte(_frozen_msec(), 100)


func test_a_stop_right_after_another_is_left_out_unless_it_is_stronger() -> void:
	var time: TimeControl = autofree(TimeControl.new())
	time.freeze(0.04)
	var first := time._frozen_until_msec
	OS.delay_msec(45)
	time.freeze(0.04)
	assert_eq(time._frozen_until_msec, first, "the world has to move in between")
	time.freeze(0.1)
	assert_gt(time._frozen_until_msec, first + 50, "a critical blow is always felt")


func test_a_stop_after_a_while_is_felt_again() -> void:
	var time: TimeControl = autofree(TimeControl.new())
	time.freeze(0.02)
	var first := time._frozen_until_msec
	OS.delay_msec(60)
	time.freeze(0.02)
	assert_gt(time._frozen_until_msec, first)


func test_a_small_shake_does_not_end_a_great_one() -> void:
	var camera := Camera3D.new()
	var shake := CameraShake.new()
	camera.add_child(shake)
	add_child_autofree(camera)
	shake.shake(0.3)
	shake.shake(0.05)
	assert_almost_eq(shake._amplitude, 0.3 * Preferences.settings.shake_strength, 0.001)


func test_the_ground_answers_the_hammer_even_when_nobody_is_struck() -> void:
	await _take_up(HAMMER)
	run._on_slash_requested()
	await wait_seconds(BeamEffect.SWEEP_SECONDS + 0.1)
	assert_eq(_shown("GroundScar"), 1)
	assert_gt(run._camera_shake._amplitude, 0.0)


func test_no_blade_breaks_the_ground() -> void:
	await _take_up(DAWN)
	run._on_slash_requested()
	await wait_seconds(BeamEffect.SWEEP_SECONDS + 0.1)
	assert_eq(_shown("GroundScar"), 0)


func test_the_hammer_shakes_a_body_harder_than_a_dagger() -> void:
	var jolts: Array[float] = []
	for weapon: int in [DAGGERS, HAMMER]:
		await _take_up(weapon)
		var enemy := _enemy_at(Vector2(2.0, 0.0))
		run._on_slash_requested()
		jolts.append(enemy._body.position.length())
	assert_gt(jolts[1], jolts[0] * 1.5)


func test_every_shot_kicks_back() -> void:
	await _take_up(PISTOL)
	run._on_slash_requested()
	assert_lt(run._player._sway.behind.x, -0.05)
	assert_gt(run._camera_shake._amplitude, 0.0)
