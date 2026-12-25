extends GutTest
## An iron point in the menus, a small light in the fight, and nothing while a gamepad is used.

var pointer: MousePointer


func before_each() -> void:
	pointer = MousePointer.new()
	add_child_autofree(pointer)


func after_each() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func test_it_is_a_reticle_only_while_the_fight_goes_on() -> void:
	assert_eq(pointer.shape, MousePointer.Shape.POINT)
	pointer.is_aiming = true
	await wait_process_frames(2)
	assert_eq(pointer.shape, MousePointer.Shape.RETICLE)
	get_tree().paused = true
	await wait_process_frames(2)
	assert_eq(pointer.shape, MousePointer.Shape.POINT, "a menu lies over the fight")


func test_a_gamepad_sends_it_away_and_the_mouse_brings_it_back() -> void:
	var button := InputEventJoypadButton.new()
	button.pressed = true
	pointer._input(button)
	assert_true(pointer.is_away)
	pointer._input(InputEventMouseMotion.new())
	assert_false(pointer.is_away)


func test_a_resting_stick_that_trembles_does_not_send_it_away() -> void:
	var motion := InputEventJoypadMotion.new()
	motion.axis_value = 0.05
	pointer._input(motion)
	assert_false(pointer.is_away)


func test_it_grows_with_the_screen_but_never_too_large() -> void:
	assert_eq(MousePointer.size_for(1080, 1.0), 44)
	assert_eq(MousePointer.size_for(2160, 1.0), 88)
	assert_eq(MousePointer.size_for(2160, 2.0), 44, "this system enlarges it by itself")
	assert_eq(MousePointer.size_for(20000, 1.0), MousePointer.LARGEST)
	assert_eq(MousePointer.size_for(480, 1.0), MousePointer.SMALLEST)


func test_it_knows_which_device_was_used_last() -> void:
	watch_signals(pointer)
	var button := InputEventJoypadButton.new()
	button.pressed = true
	pointer._input(button)
	pointer._input(button)
	assert_true(pointer.is_pad_used)
	assert_signal_emit_count(pointer, "device_changed", 1)
	pointer._input(InputEventKey.new())
	assert_false(pointer.is_pad_used, "the keyboard counts as well")
	assert_signal_emit_count(pointer, "device_changed", 2)
