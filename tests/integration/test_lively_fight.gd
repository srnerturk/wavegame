extends GutTest
## What makes the fight feel alive: steps, changing series, a blow out of the dash and the thrown crescent.

const STEP := 1.0 / 60.0

var run: Run
var player: Player
var body: CharacterModel


func before_each() -> void:
	Run._sword = Run.SWORDS[0]
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	player = run._player
	player._aims_with_mouse = false
	body = player.get_node("Body")
	await wait_physics_frames(2)


func after_each() -> void:
	Run._sword = null
	Engine.time_scale = 1.0
	for action: String in ["dash", "slash", "throw", "move_right"]:
		Input.action_release(action)


func _enemy_at(offset: Vector2, kind := EnemyCatalog.SHIELDBEARER) -> Enemy:
	var enemy: Enemy = EnemySpawner.SCENES[kind].instantiate()
	enemy.prey = player
	enemy.relief = run._room.relief
	enemy.position = player.global_position + Ground.to_world(offset)
	run.add_child(enemy)
	run._session.add_enemy(enemy.get_instance_id(), kind)
	run._enemies[enemy.get_instance_id()] = enemy
	enemy.set_physics_process(false)
	return enemy


func test_one_series_follows_another() -> void:
	var seen: Array[int] = []
	for i in 10:
		seen.append(player.play_swing(i % 3, 4.0, Vector2.RIGHT))
	assert_eq(seen, [0, 1, 2, 3, 4, 5, 6, 7, 8, 0] as Array[int])


func test_a_weapon_with_one_series_repeats_it() -> void:
	player.equip(Run.SWORDS[1])
	for i in 6:
		assert_eq(player.play_swing(i % 3, 4.0, Vector2.RIGHT), i % 3)


func test_a_blow_takes_the_legs_even_while_it_runs() -> void:
	body.move(Vector2.RIGHT)
	assert_true(body._is_running)
	player.play_swing(0, 4.0, Vector2.RIGHT)
	body.move(Vector2.RIGHT)
	assert_false(body._is_running, "it steps into the blow")
	await wait_seconds(Lunge.SLOWED_SECONDS + 0.1)
	body.move(Vector2.RIGHT)
	assert_true(body._is_running, "and runs on")


func test_a_blow_carries_the_knight_ahead() -> void:
	player.aim = Vector2.RIGHT
	var from := player.global_position.x
	run._on_slash_requested()
	await wait_physics_frames(12)
	assert_almost_eq(player.global_position.x - from, Player.STEP_AHEAD, 0.06)


func test_who_dashes_strikes_out_of_the_dash() -> void:
	Input.action_press("dash")
	assert_true(await wait_until(func() -> bool: return player._dash.is_active, 1.0))
	Input.action_press("slash")
	assert_true(await wait_until(func() -> bool: return body.is_playing(&"dawn_dash"), 0.2))
	assert_true(player._dash.is_active, "it does not wait for the end")


func test_who_holds_the_button_strikes_at_the_end_of_the_dash() -> void:
	Input.action_press("slash")
	await wait_physics_frames(3)
	Input.action_press("dash")
	assert_true(await wait_until(func() -> bool: return player._dash.is_active, 1.0))
	assert_false(body.is_playing(&"dawn_dash"))
	assert_true(await wait_until(func() -> bool: return body.is_playing(&"dawn_dash"), 0.5))


func test_the_right_button_throws_a_crescent_that_strikes_on_its_way() -> void:
	player.aim = Vector2.RIGHT
	var enemy := _enemy_at(Vector2(5.0, 0.0), EnemyCatalog.EMBER_MAGE)
	var fighter: ArenaSession.Combatant = run._session.fight._enemies[enemy.get_instance_id()]
	var health := fighter.health
	Input.action_press("throw")
	assert_true(await wait_until(func() -> bool: return body.is_playing(&"dawn_throw"), 0.5))
	assert_eq(fighter.health, health, "it is still on its way")
	assert_true(await wait_until(func() -> bool: return fighter.health < health, 1.0))
	assert_true(await wait_until(
		func() -> bool: return run.find_children("*", "LightCrescent", true, false).is_empty(), 2.0))


func test_a_new_room_takes_the_crescent_away() -> void:
	run._on_throw_requested()
	assert_eq(run._crescents.size(), 1)
	run._enter_room()
	assert_eq(run._crescents.size(), 0)


func test_the_seal_of_the_second_move_shows_only_with_one() -> void:
	run._process(0.0)
	var seal: Control = run._hud.get_node("Throw")
	assert_true(seal.visible)
	run._session._sword = TestSwords.spear()
	run._process(0.0)
	assert_false(seal.visible)


func test_an_enemy_jolts_away_from_the_blow() -> void:
	var enemy := _enemy_at(Vector2(2.0, 0.0))
	enemy.knock_back(Vector2.RIGHT)
	assert_gt(enemy._body.position.x, 0.1)
	assert_true(await wait_until(func() -> bool: return absf(enemy._body.position.x) < 0.001, 1.0))


func test_the_beam_slopes_like_the_blade() -> void:
	var placed := PlacedBeam.new(ArcBeam.new(4.0, 120.0, 10), Vector2.ZERO, Vector2.RIGHT)
	var beam := BeamEffect.create(placed, 0, 1.0).sloping(14.0)
	add_child_autofree(beam)
	var blade: Node3D = beam.get_child(0)
	assert_gt((blade.basis * Ground.to_world(Vector2.UP)).y, 0.2, "its left side rises")
	assert_almost_eq((blade.basis * Vector3.RIGHT).y, 0.0, 0.001, "and it still points ahead")


func test_the_blade_leaves_a_trail_while_it_strikes() -> void:
	player.play_swing(0, 4.0, Vector2.RIGHT)
	var trail: BladeTrail = player.find_children("*", "BladeTrail", true, false)[0]
	assert_true(await wait_until(func() -> bool: return trail.mesh.get_surface_count() > 0, 0.5))
	assert_true(await wait_until(func() -> bool: return trail.mesh.get_surface_count() == 0, 1.0))
