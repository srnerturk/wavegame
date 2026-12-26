extends GutTest
## The antique pistol in the hands of the knight, in a real run.

const PISTOL := 5
const FAR := Vector2(6.0, 0.0)

var run: Run
var player: Player
var body: CharacterModel


func before_each() -> void:
	Run._sword = Run.SWORDS[PISTOL]
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	player = run._player
	player._aims_with_mouse = false
	player.aim = Vector2.RIGHT
	body = player.get_node("Body")
	await wait_physics_frames(2)


func after_each() -> void:
	Run._sword = null
	Engine.time_scale = 1.0


func _enemy_at(offset: Vector2, kind := EnemyCatalog.SHIELDBEARER) -> Enemy:
	var enemy: Enemy = EnemySpawner.SCENES[kind].instantiate()
	enemy.prey = player
	enemy.relief = run._room.relief
	enemy.position = player.global_position + Ground.to_world(offset)
	run.add_child(enemy)
	run._on_enemy_spawned(enemy, kind)
	enemy.set_physics_process(false)
	return enemy


func _shown(kind: String) -> int:
	return run.get_children().filter(func(node: Node) -> bool:
		return node.get_script() and (node.get_script() as Script).get_global_name() == kind).size()


func _in_left_hand() -> int:
	return body._hands[CharacterModel.LEFT_HAND].get_child_count()


func test_a_shot_leaves_from_afar_without_a_step() -> void:
	_enemy_at(FAR)
	var place := player.global_position
	run._on_slash_requested()
	assert_eq(_shown("PistolShot"), 1)
	assert_eq(_shown("BeamEffect"), 0)
	assert_eq(player._trail._glowing_seconds, 0.0, "no blade, no trail")
	await wait_physics_frames(12)
	assert_lt(player.global_position.distance_to(place), 0.02)


func test_the_knight_stands_and_runs_with_the_pistol_ahead() -> void:
	var tree := body._tree.tree_root as AnimationNodeBlendTree
	for gait: StringName in [CharacterModel.IDLE, CharacterModel.RUN, CharacterModel.RUN_BACK]:
		assert_eq((tree.get_node(gait) as AnimationNodeAnimation).animation, StringName("antique_pistol_%s" % gait))
	player.equip(Run.SWORDS[0])
	assert_eq((tree.get_node(CharacterModel.RUN) as AnimationNodeAnimation).animation, CharacterModel.RUN)


func test_the_rest_is_scattered_and_then_the_left_hand_loads() -> void:
	run._on_slash_requested()
	run._on_throw_requested()
	assert_true(body.is_playing(&"antique_pistol_fan") or await wait_until(
		func() -> bool: return body.is_playing(&"antique_pistol_fan"), 0.3))
	assert_eq(run._session.shots_left, 0)
	assert_true(await wait_until(func() -> bool: return body.is_playing(&"antique_pistol_reload"), 1.0))
	assert_eq(_shown("ReloadGlints"), 1)
	assert_true(run._hud._shots.visible)
	assert_true(await wait_until(func() -> bool: return _in_left_hand() == 1, 0.5), "the flask")
	assert_true(await wait_until(func() -> bool: return run._session.shots_left == 6, 2.0))
	await wait_process_frames(2)
	assert_eq(_in_left_hand(), 0)


func test_a_dash_takes_the_tools_out_of_the_hand_but_not_the_time() -> void:
	run._on_throw_requested()
	await wait_until(func() -> bool: return _in_left_hand() == 1, 1.5)
	Input.action_press("dash")
	await wait_physics_frames(2)
	Input.action_release("dash")
	await wait_process_frames(2)
	assert_eq(_in_left_hand(), 0)
	assert_true(run._session.is_reloading)


func test_the_great_beam_stands_and_strikes_whoever_steps_into_it_once() -> void:
	var early := _enemy_at(FAR, EnemyCatalog.EMBER_GOLEM)
	var late := _enemy_at(Vector2(6.0, 5.0), EnemyCatalog.EMBER_GOLEM)
	run._session.tick(BossStages.CHANGE_SECONDS)
	var health := func(enemy: Enemy) -> int: return run._session.fight._enemies[enemy.get_instance_id()].health
	var full: int = health.call(late)
	run._session._charge.fill()
	run._on_special_requested()
	assert_true(await wait_until(func() -> bool: return health.call(early) < full, 1.5))
	assert_eq(health.call(late), full)
	var place := player.global_position
	Input.action_press("move_down")
	late.global_position = early.global_position + Vector3(2.5, 0.0, 0.0)
	assert_true(await wait_until(func() -> bool: return health.call(late) < full, 0.5))
	var struck: int = health.call(late)
	assert_eq(struck, health.call(early))
	await wait_seconds(0.5)
	assert_eq(health.call(late), struck, "nobody feels it twice")
	assert_true(player.is_protected)
	assert_lt(player.global_position.distance_to(place), 0.02, "it is held still")
	assert_true(await wait_until(func() -> bool: return not player.is_protected, 1.5))
	await wait_physics_frames(10)
	Input.action_release("move_down")
	assert_gt(player.global_position.distance_to(place), 0.1)


func test_it_helps_to_aim_more_than_a_blade() -> void:
	var beside: Array[Vector2] = [Vector2.from_angle(deg_to_rad(32.0)) * 6.0]
	assert_almost_eq(player.aim_blow(beside), beside[0].normalized(), Vector2.ONE * 0.001)
	player.equip(Run.SWORDS[0])
	assert_eq(player.aim_blow([beside[0].normalized() * 2.0] as Array[Vector2]), Vector2.RIGHT)


func test_the_knight_shoots_nearly_at_a_run() -> void:
	run._on_slash_requested()
	assert_gte(player._lunge.run_share, 0.85)
	player.equip(Run.SWORDS[0])
	player.lunge(Vector2.RIGHT, 0.0, [] as Array[Vector2])
	assert_eq(player._lunge.run_share, Lunge.SLOWED_SHARE)


func test_a_bullet_pushes_further_than_a_blade() -> void:
	# Tough enough to outlive a critical shot: the dead are not pushed.
	var enemy := _enemy_at(Vector2(4.0, 0.0), EnemyCatalog.BLIND_LIBRARIAN)
	await wait_physics_frames(1)
	var from := enemy.global_position.x
	run._on_slash_requested()
	assert_gt(enemy.global_position.x - from, Enemy.KNOCKBACK_DISTANCE + 0.2)


func test_a_perfect_dodge_loads_it_and_the_star_shines_at_once() -> void:
	run._on_throw_requested()
	assert_true(await wait_until(func() -> bool: return run._session.is_reloading, 1.0))
	assert_eq(_shown("ReloadGlints"), 1)
	run._reward_dodge()
	assert_eq(run._session.shots_left, 6)
	await wait_seconds(ReloadGlints.AFTERGLOW_SECONDS + 0.3)
	assert_eq(_shown("ReloadGlints"), 0)


func test_the_left_hand_is_as_quick_as_the_loading() -> void:
	run._session.reload_started.emit(0.35)
	assert_true(await wait_until(func() -> bool: return _in_left_hand() == 1, 0.12), "the flask comes sooner")
	assert_true(body.is_playing(&"antique_pistol_reload"))
	await wait_seconds(0.3)
	assert_eq(_in_left_hand(), 0, "and all is put away in time")
	assert_true(await wait_until(func() -> bool: return not body.is_playing(&"antique_pistol_reload"), 0.35))
