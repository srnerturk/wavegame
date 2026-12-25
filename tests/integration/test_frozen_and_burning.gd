extends GutTest
## Ice and fire show on an enemy what the rules say.

var prey: Node3D


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func _enter_runner(distance: float) -> Enemy:
	var enemy: Enemy = load("res://game/enemies/runner.tscn").instantiate()
	enemy.prey = prey
	enemy.position = Vector3(distance, 0.0, 0.0)
	add_child_autofree(enemy)
	return enemy


func _shells(enemy: Enemy) -> int:
	return enemy.find_children("*", "FrostShell", true, false).size()


func _flames(enemy: Enemy) -> int:
	return enemy.find_children("*", "BurningFlames", true, false).size()


func test_a_frozen_enemy_stands_still_and_then_goes_on() -> void:
	var enemy := _enter_runner(5.0)
	await wait_seconds(0.8)
	enemy.freeze(0.5)
	assert_eq(_shells(enemy), 1)
	var place := enemy.global_position
	await wait_seconds(0.3)
	assert_eq(enemy.global_position, place)
	await wait_seconds(0.8)
	assert_lt(enemy.global_position.x, place.x)
	assert_eq(_shells(enemy), 0)


func test_a_frozen_enemy_does_not_strike() -> void:
	var enemy := _enter_runner(0.9)
	watch_signals(enemy)
	await wait_for_signal(enemy.attack_started, 2.0)
	enemy.freeze(1.0)
	await wait_seconds(0.7)
	assert_signal_not_emitted(enemy, "struck_prey")


func test_ice_that_is_renewed_does_not_pile_up() -> void:
	var enemy := _enter_runner(5.0)
	enemy.freeze(1.0)
	enemy.freeze(1.0)
	assert_eq(_shells(enemy), 1)


func test_flames_stay_on_an_enemy_as_long_as_it_burns() -> void:
	var enemy := _enter_runner(5.0)
	enemy.burn(0.3)
	assert_eq(_flames(enemy), 1)
	await wait_seconds(0.3 + BurningFlames.LIFE_SECONDS + 0.3)
	assert_eq(_flames(enemy), 0)
