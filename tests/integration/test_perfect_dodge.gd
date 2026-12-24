extends GutTest
## Every blow announces how close it is, and a dash in its last moment is rewarded.

const LAST_MOMENT := CounterBlow.LAST_MOMENT_SECONDS

var prey: Node3D


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func after_each() -> void:
	Run._sword = null
	Engine.time_scale = 1.0


func _enter(kind: String, distance: float) -> Enemy:
	var enemy: Enemy = load("res://game/enemies/%s.tscn" % kind).instantiate()
	enemy.prey = prey
	enemy.position = Vector3(distance, 0.0, 0.0)
	add_child_autofree(enemy)
	return enemy


func test_a_blow_is_close_only_at_the_end_of_its_windup(
	params: Array = use_parameters([["runner", 0.9], ["bomber", 1.2], ["frostling", 0.9]])
) -> void:
	var enemy := _enter(params[0], params[1])
	assert_false(enemy.is_about_to_strike(LAST_MOMENT))
	await wait_for_signal(enemy.attack_started, 2.5)
	assert_false(enemy.is_about_to_strike(LAST_MOMENT), "it has only begun")
	assert_true(await wait_until(func() -> bool: return enemy.is_about_to_strike(LAST_MOMENT), 1.0))
	prey.position = Vector3(20, 0, 0)
	assert_false(enemy.is_about_to_strike(LAST_MOMENT), "nobody stands there any more")


func test_a_frozen_enemy_is_no_danger() -> void:
	var enemy := _enter("runner", 0.9)
	await wait_until(func() -> bool: return enemy.is_about_to_strike(LAST_MOMENT), 2.5)
	enemy.freeze(3.0)
	assert_false(enemy.is_about_to_strike(LAST_MOMENT))


func test_an_arrow_is_close_when_it_is_on_its_way_here(
	params: Array = use_parameters([[2.5, 0.0, true], [6.0, 0.0, false], [2.5, 1.5, false], [-1.5, 0.0, false]])
) -> void:
	var arrow: Arrow = load("res://game/enemies/arrow.tscn").instantiate()
	arrow.prey = prey
	arrow.direction = Vector2.LEFT
	arrow.position = Vector3(params[0], 0, params[1])
	add_child_autofree(arrow)
	arrow.set_physics_process(false)
	assert_eq(arrow.is_about_to_strike(LAST_MOMENT), params[2])


func test_burning_ground_is_close_just_before_it_ignites() -> void:
	var patch: FirePatch = load("res://game/enemies/fire_patch.tscn").instantiate()
	patch.prey = prey
	add_child_autofree(patch)
	assert_false(patch.is_about_to_strike(LAST_MOMENT))
	patch._seconds = patch.warning_seconds - 0.1
	assert_true(patch.is_about_to_strike(LAST_MOMENT))
	patch._seconds = patch.warning_seconds + 0.1
	assert_false(patch.is_about_to_strike(LAST_MOMENT), "running through fire is no feat")


func test_a_dash_in_the_last_moment_slows_time_and_charges_the_sword() -> void:
	Run._sword = Run.SWORDS[0]
	var run: Run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	run._player.dash_started.emit(Vector2.RIGHT)
	assert_false(run._session.is_counter_ready, "nobody was about to strike")
	run._spawner.spawn([EnemyCatalog.RUNNER])
	var enemy: Enemy = run._enemies.values()[0]
	enemy.global_position = run._player.global_position + Vector3(0.9, 0, 0)
	await wait_until(func() -> bool: return enemy.is_about_to_strike(LAST_MOMENT), 2.5)
	run._player.dash_started.emit(Vector2.RIGHT)
	assert_true(run._session.is_counter_ready)
	assert_lt(Engine.time_scale, 1.0)
