extends GutTest
## A duellist: every blow is announced, can be escaped, and he rises once.

const Scene := preload("res://game/enemies/boss/dawnless_commander.tscn")

var prey: Node3D
var commander: DawnlessCommander


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func _enter(distance: float, attacks: Array[String] = []) -> void:
	commander = Scene.instantiate()
	commander.prey = prey
	prey.position = Vector3(distance, 0, 0)
	for attack in commander.find_children("*", "BossAttack", false, false):
		if not attack.name in attacks:
			commander.remove_child(attack)
			attack.free()
	add_child_autofree(commander)
	watch_signals(commander)
	await wait_for_signal(commander.attack_started, 4.0)


func _marks(attack: String) -> Array:
	return commander.get_node(attack).find_children("*", "DangerMark", true, false).filter(
		func(mark: DangerMark) -> bool: return mark.visible)


func test_his_cuts_strike_whoever_stays() -> void:
	await _enter(2.0, ["Duel"])
	assert_eq(_marks("Duel").size(), 1)
	assert_signal_not_emitted(commander, "struck_prey")
	await wait_seconds(DuelAttack.FIRST_WINDUP + 0.1)
	assert_signal_emit_count(commander, "struck_prey", 1)
	assert_signal_emitted_with_parameters(commander, "blow_fell", [DuelAttack.BLOW])


func test_a_cut_is_escaped_by_leaving_its_circle() -> void:
	await _enter(2.0, ["Duel"])
	prey.position = Vector3(2.0, 0, 6.0)
	await wait_seconds(DuelAttack.FIRST_WINDUP + 0.1)
	assert_signal_not_emitted(commander, "struck_prey")


func test_every_cut_follows_its_prey_anew() -> void:
	await _enter(2.0, ["Duel"])
	prey.position = Vector3(2.0, 0, 3.0)
	await wait_seconds(DuelAttack.FIRST_WINDUP + DuelAttack.NEXT_WINDUP + 0.1)
	assert_signal_emit_count(commander, "struck_prey", 1)


func test_the_lunge_crosses_its_lane_and_misses_beside_it() -> void:
	await _enter(6.0, ["Lunge"])
	assert_eq(_marks("Lunge").size(), 1)
	prey.position.z = 2.0
	await wait_seconds(LungeAttack.WINDUP_SECONDS + LungeAttack.LENGTH / LungeAttack.SPEED + 0.1)
	assert_signal_not_emitted(commander, "struck_prey")
	assert_gt(commander.global_position.x, 5.0)


func test_the_lunge_strikes_whoever_stands_in_its_way() -> void:
	await _enter(6.0, ["Lunge"])
	assert_signal_not_emitted(commander, "blow_fell")
	await wait_seconds(LungeAttack.WINDUP_SECONDS + 0.5)
	assert_signal_emitted(commander, "struck_prey")
	assert_signal_emitted_with_parameters(commander, "blow_fell", [LungeAttack.BLOW])


func test_in_the_storm_he_lunges_three_times() -> void:
	await _enter(6.0, ["Lunge"])
	commander.stage = 3
	var attack: LungeAttack = commander.get_node("Lunge")
	assert_eq(attack.thrusts(), 3)
	commander.stage = 1
	assert_eq(attack.thrusts(), 1)


func test_crescents_fly_out_from_the_second_stage_on() -> void:
	commander = Scene.instantiate()
	assert_eq((commander.get_node("Crescents") as BossAttack).first_stage, 2)
	assert_eq((commander.get_node("Guards") as BossAttack).first_stage, 2)
	commander.free()
	await _enter(6.0, [])
	var attack: CrescentAttack = load("res://game/enemies/boss/crescent_attack.gd").new()
	commander.add_child(attack)
	attack.start()
	assert_eq(attack.find_children("*", "DangerMark", true, false).size(), CrescentAttack.COUNT)
	assert_signal_not_emitted(commander, "threat_released")
	for i in 60:
		attack.advance(1.0 / 60.0)
	assert_signal_emit_count(commander, "threat_released", CrescentAttack.COUNT)
	for parameters: Array in get_signal_parameters_all(commander):
		(parameters[0] as Node).free()


func get_signal_parameters_all(from: Object) -> Array:
	return range(CrescentAttack.COUNT).map(
		func(i: int) -> Array: return get_signal_parameters(from, "threat_released", i))


func test_he_kneels_as_ice_and_rises_into_a_storm() -> void:
	await _enter(5.0, ["Lunge"])
	commander.enter_stage(3)
	assert_eq(_marks("Lunge").size(), 0)
	await wait_seconds(1.0)
	assert_eq(commander.find_children("*", "FrostShell", true, false).size(), 1)
	assert_eq(commander.find_children("*", "Snowstorm", true, false).size(), 0)
	await wait_seconds(BossStages.RISE_SECONDS - 0.9)
	assert_eq(commander.find_children("*", "FrostShell", true, false).filter(
		func(shell: Node) -> bool: return shell == commander._ice).size(), 0)
	assert_eq(commander.find_children("*", "Snowstorm", true, false).size(), 1)
	assert_signal_emitted(commander, "roared")
	assert_signal_emitted(commander, "knelt")
	assert_signal_emitted(commander, "ice_broken")
	assert_signal_emitted(commander, "storm_rose")


func test_nothing_moves_or_freezes_him() -> void:
	await _enter(5.0)
	var place := commander.global_position
	commander.knock_back(Vector2.DOWN)
	assert_eq(commander.global_position, place)
