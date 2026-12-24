extends GutTest
## It never fights. It rings, again and again, unless somebody comes too close or stops it.

var prey: Node3D
var ringer: BellRinger


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)
	ringer = load("res://game/enemies/bell_ringer.tscn").instantiate()
	ringer.prey = prey
	ringer.position = Vector3(8, 0, 0)
	add_child_autofree(ringer)
	watch_signals(ringer)


func test_the_swing_can_be_seen_before_the_bell_sounds() -> void:
	await wait_for_signal(ringer.attack_started, 5.0)
	assert_signal_not_emitted(ringer, "bell_rung")
	var began := Engine.get_physics_frames()
	await wait_for_signal(ringer.bell_rung, 2.0)
	var seconds := float(Engine.get_physics_frames() - began) / Engine.physics_ticks_per_second
	assert_almost_eq(seconds, BellRinger.SWING_SECONDS, 0.06)


func test_the_bell_harms_nobody() -> void:
	await wait_for_signal(ringer.bell_rung, 6.0)
	assert_signal_not_emitted(ringer, "struck_prey")
	assert_false(ringer.is_about_to_strike(1.0))


func test_ice_silences_it() -> void:
	await wait_for_signal(ringer.attack_started, 5.0)
	ringer.freeze(3.0)
	await wait_seconds(BellRinger.SWING_SECONDS + 0.2)
	assert_signal_not_emitted(ringer, "bell_rung")


func test_it_runs_instead_of_ringing_when_somebody_comes_close() -> void:
	prey.position = Vector3(6, 0, 0)
	await wait_seconds(1.0)
	assert_signal_not_emitted(ringer, "attack_started")
	assert_gt(ringer.global_position.x, 9.0)
