extends GutTest
## The Shadow Sage: he splits, he drinks the light, and in the end he is the knight's own shadow.

const Scene := preload("res://game/enemies/boss/shadow_sage.tscn")

var prey: Node3D
var sage: ShadowSage


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func _enter(distance: float, attacks: Array[String]) -> void:
	sage = Scene.instantiate()
	sage.prey = prey
	prey.position.x = distance
	for attack in sage.find_children("*", "BossAttack", false, false):
		if not attack.name in attacks:
			sage.remove_child(attack)
			attack.free()
	add_child_autofree(sage)
	watch_signals(sage)


func _until(signal_name: String, seconds := 6.0) -> bool:
	return await wait_until(func() -> bool: return get_signal_emit_count(sage, signal_name) > 0, seconds)


func test_he_splits_like_a_mirage() -> void:
	await _enter(5.0, ["Split"])
	assert_true(await _until("split"))
	assert_eq((get_signal_parameters(sage, "split")[0] as Array).size(), 2)


func test_being_found_staggers_him() -> void:
	await _enter(5.0, ["Claw"])
	await _until("attack_started")
	sage.stagger()
	assert_true(sage.is_staggered)
	assert_true(await wait_until(func() -> bool: return not sage.is_staggered, Mirage.STAGGER_SECONDS + 1.0))


func test_ink_warns_before_it_falls() -> void:
	await _enter(5.0, ["Ink"])
	assert_true(await _until("threat_released"))
	var drop: Threat = get_signal_parameters(sage, "threat_released", 0)[0]
	add_child_autofree(drop)
	var blows: Array[int] = []
	drop.struck_prey.connect(func() -> void: blows.append(1))
	await wait_seconds(InkDrop.WARNING_SECONDS - 0.2)
	assert_eq(blows.size(), 0)
	await wait_seconds(0.4)
	assert_gt(blows.size(), 0)


func _drink() -> DarkCandles:
	await _enter(5.0, ["Swallow"])
	sage.enter_stage(2)
	assert_true(await _until("light_drawn"))
	var candles := DarkCandles.new([Vector2(4.0, 0.0), Vector2(-4.0, 0.0)])
	sage.light = SwallowedLight.new(candles)
	return candles


func test_he_drinks_the_light_only_in_his_second_stage() -> void:
	await _enter(5.0, ["Swallow"])
	assert_false(await _until("light_drawn", 2.5))
	sage.enter_stage(2)
	assert_true(await _until("light_drawn"))


func test_he_falls_when_the_light_is_taken_back() -> void:
	var candles: DarkCandles = await _drink()
	sage.light.tick(SwallowedLight.DRAWING_SECONDS)
	await wait_seconds(Enemy.EMERGE_SECONDS + 0.1)
	assert_signal_not_emitted(sage, "light_burst")
	candles.light_all()
	sage.light.tick(0.1)
	await wait_physics_frames(2)
	assert_signal_emit_count(sage, "light_burst", 1)
	sage.light.tick(SwallowedLight.OPEN_SECONDS)
	assert_true(await wait_until(func() -> bool: return sage._attack == null, 3.0))


func test_every_time_he_drinks_there_is_one_more_trick() -> void:
	await _enter(5.0, ["Swallow"])
	var swallow: SwallowAttack = sage.get_node("Swallow")
	for times: int in [1, 2, 3]:
		swallow.start()
		sage.light = SwallowedLight.new(DarkCandles.new([Vector2.ZERO]))
		sage.light.tick(SwallowedLight.DRAWING_SECONDS)
		swallow.advance(0.1)
		assert_signal_emit_count(sage, "snuffers_called", maxi(0, times - 1))
		assert_signal_emit_count(sage, "false_candle_set", maxi(0, times - 2))


func test_he_ends_as_the_shadow_of_the_knight(sword: SwordResource = use_parameters(Run.SWORDS)) -> void:
	await _enter(2.5, ["Series"])
	sage.enter_stage(3)
	assert_true(await _until("shape_taken"))
	sage.take_shape(sword)
	assert_true(await _until("blow_struck", 8.0))
	var placed: PlacedBeam = get_signal_parameters(sage, "blow_struck")[0]
	assert_eq(placed.beam.reach, sword.to_sword().beam.reach)
	assert_true(await wait_until(
		func() -> bool: return get_signal_emit_count(sage, "blow_struck") == ShadowSeries.WINDUPS.size(), 6.0))
	sage.fall()
	assert_true((sage.get_node("Body") as Node3D).visible, "his own face at the end")
