extends GutTest
## Dash and "choose" are the same button. Whoever still dashes when a screen opens by itself chooses nothing.

var screen: BoonScreen


func before_each() -> void:
	screen = load("res://game/shop/boon_screen.tscn").instantiate()
	add_child_autofree(screen)
	screen.open([BoonCatalog.find(&"dash_fire"), BoonCatalog.find(&"dash_ice")], BoonSet.new())
	watch_signals(screen)


func _press(event: InputEvent) -> void:
	for is_pressed: bool in [true, false]:
		event.set("pressed", is_pressed)
		get_viewport().push_input(event.duplicate())
	await wait_process_frames(1)


func _space() -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = KEY_SPACE
	event.physical_keycode = KEY_SPACE
	return event


func _button() -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_A
	return event


func test_a_late_dash_takes_no_gift(event: InputEvent = use_parameters([_space(), _button()])) -> void:
	await _press(event)
	assert_signal_not_emitted(screen, "chosen")
	await wait_seconds(LatePress.GRACE_SECONDS + 0.1)
	await _press(event)
	assert_signal_emitted_with_parameters(screen, "chosen", [0])


func test_every_opening_begins_anew() -> void:
	await wait_seconds(LatePress.GRACE_SECONDS + 0.1)
	screen.hide()
	screen.open([BoonCatalog.find(&"dash_fire")], BoonSet.new())
	await _press(_space())
	assert_signal_not_emitted(screen, "chosen")


func test_every_screen_that_opens_by_itself_waits(
	path: String = use_parameters(["shop/shop_screen", "shop/reward_screen", "shop/boon_screen", "hud/run_end_screen"])
) -> void:
	var other: Node = load("res://game/%s.tscn" % path).instantiate()
	add_child_autofree(other)
	assert_eq(other.get_children().filter(func(child: Node) -> bool: return child is LatePress).size(), 1)
