extends GutTest
## The boss inside a real run: from its entrance to the end screen.

var run: Run
var golem: EmberGolem


func before_each() -> void:
	Run._sword = Run.SWORDS[0]
	Run._is_boss_trial = true
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	var frames := 0
	while run._golem == null and frames < 60:
		await wait_physics_frames(1)
		frames += 1
	golem = run._golem


func after_each() -> void:
	Run._sword = null
	Run._is_boss_trial = false
	Engine.time_scale = 1.0


func _wait(seconds: float) -> void:
	await wait_physics_frames(roundi(seconds * 60.0))


func _wound(damage: int) -> void:
	var id := golem.get_instance_id()
	run._show_hits(run._session._settle(run._session.fight.damage_enemies([id], damage)), 0)


func test_a_boss_trial_starts_in_front_of_the_boss_with_some_items() -> void:
	assert_true(run._session.is_boss_fight)
	assert_not_null(golem)
	assert_eq(run._session.inventory.items.size(), Run.TRIAL_ITEMS)


func test_the_rules_and_the_body_change_stages_together() -> void:
	await _wait(1.1)
	_wound(400)
	assert_eq(golem.stage, 2)


func test_its_roar_brings_guards_into_the_room() -> void:
	var before := run._enemies.size()
	golem.guards_called.emit()
	assert_eq(run._enemies.size(), before + RunSession.GUARDS)


func test_a_crushing_blow_takes_two_hearts() -> void:
	# The random items may bring a ward that takes the first blow.
	if run._session.inventory.grants_shield:
		run._session.hearts.take_hit()
	var hearts := run._session.hearts.current
	golem.prey_crushed.emit()
	assert_eq(run._session.hearts.current, hearts - RunSession.HEAVY_HIT_HEARTS)


func test_its_fall_ends_the_run_and_takes_its_guards_along() -> void:
	golem.guards_called.emit()
	await _wait(1.1)
	_wound(900)
	assert_true(run._session.did_win)
	assert_eq(run._enemies.size(), 0)
	var end: RunEndScreen = run.get_node("RunEndScreen")
	assert_false(end.visible, "the show comes first")
	var began := Time.get_ticks_msec()
	while not end.visible and Time.get_ticks_msec() - began < 5000:
		await wait_process_frames(1)
	assert_true(end.visible)
	assert_lt(Time.get_ticks_msec() - began, 3300)
	assert_false(is_instance_valid(golem))
