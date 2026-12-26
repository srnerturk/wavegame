extends GutTest
## What a run has won is shown piece by piece. Whoever cannot wait presses once.

var screen: RunEndScreen
var run: RunSession
var tracker: ProgressTracker


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new([3, 5, 8, 1]))
	tracker = ProgressTracker.new(run, Progress.new(), FakeProgressStore.new())
	screen = load("res://game/hud/run_end_screen.tscn").instantiate()
	add_child_autofree(screen)


func after_each() -> void:
	Engine.time_scale = 1.0


func _win_twice() -> void:
	tracker._level_reward = &"pistol_powder"
	tracker._opened_pistol = true
	tracker._opened_level = 4
	run._did_win = true
	screen.show_result(run, tracker)


func _press(event: InputEvent) -> void:
	for is_pressed: bool in [true, false]:
		event.set("pressed", is_pressed)
		get_viewport().push_input(event.duplicate())
	await wait_process_frames(1)


func _button(index: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = index
	return event


func _prizes() -> Array[Node]:
	return screen.get_node("%Unlocked").get_children()


func _medals() -> Array:
	return _prizes().map(func(prize: Node) -> Medal: return prize.get_child(0))


func _alpha(node: String) -> float:
	return (screen.get_node(node) as CanvasItem).modulate.a


func test_the_prizes_come_one_after_another_and_then_the_rest() -> void:
	var seen: Array = []
	screen.parade.revealed.connect(func(prize: Control) -> void:
		seen.append([prize, _prizes().map(func(other: Control) -> float: return other.modulate.a), _alpha("%Choices")]))
	_win_twice()
	assert_eq(_prizes().map(func(prize: Control) -> float: return prize.modulate.a), [0.0, 0.0])
	assert_eq(_alpha("%Choices"), 0.0)
	assert_true(await wait_until(func() -> bool: return not screen.parade.is_playing, 7.0))
	assert_eq(seen.map(func(moment: Array) -> Control: return moment[0]),
		[screen.get_node("%Opened"), _prizes()[0], _prizes()[1]], "the level comes first")
	assert_eq(seen[1][1][1], 0.0, "the next one waits")
	assert_eq(seen[2][2], 0.0, "and everything else waits for the last one")
	for node: String in ["%Opened", "%Items", "%Ahead", "%Choices"]:
		assert_almost_eq(_alpha(node), 1.0, 0.01, node)
	for prize: Control in _prizes():
		assert_eq([prize.modulate, prize.scale], [Color.WHITE, Vector2.ONE])


func test_one_press_shows_everything_and_presses_nothing_else(
	event: InputEvent = use_parameters([_button(JOY_BUTTON_A), _button(JOY_BUTTON_B), _space(), _click()])
) -> void:
	watch_signals(screen)
	_win_twice()
	await wait_seconds(LatePress.GRACE_SECONDS + 0.05)
	await _press(event)
	assert_false(screen.parade.is_playing)
	assert_eq(_alpha("%Choices"), 1.0)
	assert_eq((_prizes()[1] as Control).modulate.a, 1.0)
	for medal: Medal in _medals():
		assert_eq(medal.picture().modulate, Color.WHITE)
		assert_eq(medal.find_children("*", "RewardBurst", true, false), [], "no light is left over them")
	assert_string_contains((screen.get_node("%Score") as Label).text, tr("RUN_SCORE") % CountLabel.written(run.total_score))
	assert_signal_not_emitted(screen, "retried")
	assert_eq(get_viewport().gui_get_focus_owner(), screen.get_node("%Retry"))
	await _press(_button(JOY_BUTTON_A))
	assert_signal_emitted(screen, "retried")


func _space() -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = KEY_SPACE
	event.physical_keycode = KEY_SPACE
	return event


func _click() -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	return event


func test_the_volume_key_skips_nothing() -> void:
	_win_twice()
	await wait_seconds(LatePress.GRACE_SECONDS + 0.05)
	var louder := InputEventKey.new()
	louder.keycode = KEY_VOLUMEUP
	louder.physical_keycode = KEY_VOLUMEUP
	await _press(louder)
	assert_true(screen.parade.is_playing)


func test_a_blow_struck_too_late_skips_nothing() -> void:
	_win_twice()
	await _press(_click())
	assert_true(screen.parade.is_playing)


func test_a_run_that_won_nothing_offers_the_next_at_once() -> void:
	watch_signals(screen)
	screen.show_result(run, tracker)
	assert_false(screen.parade.is_playing)
	assert_eq(_alpha("%Choices"), 1.0)
	await wait_seconds(LatePress.GRACE_SECONDS + 0.05)
	await _press(_button(JOY_BUTTON_A))
	assert_signal_emitted(screen, "retried")


func test_slow_motion_does_not_hold_it_up() -> void:
	Engine.time_scale = 0.05
	_win_twice()
	var start := Time.get_ticks_msec()
	while screen.parade.is_playing and Time.get_ticks_msec() - start < 7000:
		await get_tree().process_frame
	assert_false(screen.parade.is_playing)


func test_every_prize_is_heard() -> void:
	var heard: Array[StringName] = []
	var listen := func(id: StringName) -> void: heard.append(id)
	ScreenBoard.played.connect(listen)
	_win_twice()
	await wait_until(func() -> bool: return not screen.parade.is_playing, 7.0)
	ScreenBoard.played.disconnect(listen)
	assert_eq(heard.count(RunSounds.GOAL), 3, "the opened level and both medals")


func test_light_strikes_a_medal_and_the_pistol_is_forged() -> void:
	var kinds: Array[String] = []
	screen.parade.revealed.connect(func(prize: Control) -> void:
		if prize.get_child_count() > 0:
			var effect: Node = prize.get_child(0).get_child(-1)
			kinds.append((effect.get_script() as Script).get_global_name()))
	_win_twice()
	await wait_until(func() -> bool: return not screen.parade.is_playing, 7.0)
	assert_eq(kinds, ["RewardBurst", "PistolForging"])
