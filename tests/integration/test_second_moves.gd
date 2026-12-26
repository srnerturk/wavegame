extends GutTest
## What the right button does with every weapon, and enemies that fly where a heavy blow sends them.

const DAWN := 0
const SPEAR := 1
const HAMMER := 2
const DAGGERS := 3
const WHIP := 4

var run: Run
var player: Player
var body: CharacterModel


func after_each() -> void:
	Run._sword = null
	Engine.time_scale = 1.0


func _begin(sword: int) -> void:
	Run._sword = Run.SWORDS[sword]
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	player = run._player
	player._aims_with_mouse = false
	player.aim = Vector2.RIGHT
	body = player.get_node("Body")
	await wait_physics_frames(2)


func _enemy_at(offset: Vector2, kind := EnemyCatalog.EMBER_MAGE) -> Enemy:
	var enemy: Enemy = EnemySpawner.SCENES[kind].instantiate()
	enemy.prey = player
	enemy.relief = run._room.relief
	enemy.position = player.global_position + Ground.to_world(offset)
	run.add_child(enemy)
	run._on_enemy_spawned(enemy, kind)
	enemy._emerging_seconds = Enemy.EMERGE_SECONDS
	return enemy


func _health_of(enemy: Enemy) -> int:
	return run._session.fight._enemies[enemy.get_instance_id()].health


func _distance_to(enemy: Enemy) -> float:
	return Ground.to_plane(enemy.global_position - player.global_position).length()


func test_a_spear_waits_until_it_is_called_back() -> void:
	await _begin(SPEAR)
	run._on_throw_requested()
	var crescent: LightCrescent = run._crescents[0]
	assert_true(await wait_until(func() -> bool: return crescent.flight.is_stuck, 1.0))
	run._on_throw_requested(false)
	assert_true(crescent.flight.is_stuck, "a held button does not call it")
	run._on_throw_requested()
	assert_false(crescent.flight.is_stuck)
	assert_true(await wait_until(func() -> bool: return run._crescents.is_empty(), 1.0))


func test_daggers_fly_as_a_fan() -> void:
	await _begin(DAGGERS)
	run._on_throw_requested()
	assert_eq(run._crescents.size(), SecondStrike.FAN_BLADES)
	assert_true(await wait_until(func() -> bool: return run._crescents.is_empty(), 1.0))


func test_a_hammer_leaps_unharmed_and_strikes_where_it_lands() -> void:
	await _begin(HAMMER)
	var enemy := _enemy_at(Vector2(4.0, 1.0), EnemyCatalog.SHIELDBEARER)
	enemy.set_physics_process(false)
	var from := player.global_position.x
	var fresh := _health_of(enemy)
	run._on_throw_requested()
	await wait_physics_frames(10)
	assert_false(player.try_hurt(), "nobody reaches it in the air")
	assert_gt(body.position.y, 0.5)
	assert_eq(_health_of(enemy), fresh)
	await wait_physics_frames(25)
	assert_gt(player.global_position.x - from, 2.0)
	assert_almost_eq(body.position.y, 0.0, 0.05)
	assert_true(player.try_hurt())


func test_a_leap_goes_to_the_enemy_it_is_aimed_at() -> void:
	await _begin(HAMMER)
	var enemy := _enemy_at(Vector2(3.0, 0.0))
	enemy.set_physics_process(false)
	run._session.fight._enemies[enemy.get_instance_id()].health = 500
	var health := _health_of(enemy)
	run._on_throw_requested()
	await wait_physics_frames(35)
	assert_lt(_distance_to(enemy), 1.6)
	assert_lt(_health_of(enemy), health)


func test_a_whip_draws_an_enemy_in() -> void:
	await _begin(WHIP)
	var enemy := _enemy_at(Vector2(6.0, 0.0), EnemyCatalog.EMBER_MAGE)
	run._session.fight._enemies[enemy.get_instance_id()].health = 500
	run._on_throw_requested()
	assert_true(await wait_until(func() -> bool: return _distance_to(enemy) < Enemy.REELED_IN_DISTANCE + 0.4, 0.6))


func test_a_heavy_blow_throws_an_enemy_far() -> void:
	await _begin(DAWN)
	var enemy := _enemy_at(Vector2(2.0, 0.0))
	enemy.throw_back(Vector2.RIGHT)
	await wait_physics_frames(20)
	assert_gt(_distance_to(enemy), 2.0 + Enemy.THROWN_DISTANCE - 0.3)


func test_whoever_is_thrown_against_a_wall_is_hurt_once() -> void:
	await _begin(DAWN)
	var enemy := _enemy_at(Vector2(2.0, 0.0))
	run._session.fight._enemies[enemy.get_instance_id()].health = 500
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(0.5, 3.0, 6.0)
	wall.add_child(shape)
	wall.position = enemy.position + Vector3(1.8, 1.0, 0.0)
	run.add_child(wall)
	await wait_physics_frames(2)
	watch_signals(enemy)
	enemy.throw_back(Vector2.RIGHT)
	await wait_physics_frames(25)
	assert_signal_emit_count(enemy, "crashed", 1)
	assert_eq(_health_of(enemy), 500 - RunSession.CRASH_DAMAGE)


func test_a_finisher_throws_back_and_a_first_blow_does_not() -> void:
	await _begin(DAWN)
	var enemy := _enemy_at(Vector2(2.0, 0.0))
	run._session.fight._enemies[enemy.get_instance_id()].health = 500
	run._on_slash_requested()
	assert_false(enemy.is_thrown)
	run._session.dash_began()
	run._on_slash_requested()
	assert_true(enemy.is_thrown)


func test_a_boss_is_neither_thrown_nor_drawn_in() -> void:
	await _begin(WHIP)
	var boss: Boss = load("res://game/enemies/boss/ember_golem.tscn").instantiate()
	boss.prey = player
	boss.relief = run._room.relief
	boss.position = player.global_position + Vector3(5.0, 0.0, 0.0)
	run.add_child(boss)
	boss.throw_back(Vector2.RIGHT)
	boss.reel_in(Vector2.ZERO)
	assert_false(boss.is_thrown)


func test_the_seal_shows_the_weapon() -> void:
	await _begin(HAMMER)
	run._process(0.0)
	var icon: TextureRect = run._hud.get_node("Throw/Icon")
	assert_eq(icon.texture, ItemCard.picture_of(&"hammer"))
