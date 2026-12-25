extends GutTest
## A lesson is one sentence and the key it needs, on a board that hangs from the top of the screen.

const SCREEN := Vector2(1920, 1080)
const MOVE: Array[StringName] = [&"move_up", &"move_left", &"move_down", &"move_right"]
const LESSONS: Array[String] = [
	"LESSON_WALK", "LESSON_DASH", "LESSON_STRIKE", "LESSON_DODGE", "LESSON_THROW", "LESSON_SPECIAL"]

var prompt: LessonPrompt

var _language := TranslationServer.get_locale()


func before_each() -> void:
	_take_mouse()
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	prompt = LessonPrompt.new()
	picture.add_child(prompt)


func after_each() -> void:
	_take_mouse()
	TranslationServer.set_locale(_language)


func _take_mouse() -> void:
	Pointer._input(InputEventMouseMotion.new())


func _take_pad() -> void:
	var button := InputEventJoypadButton.new()
	button.pressed = true
	Pointer._input(button)


func _present(text_key: String, actions: Array[StringName] = [&"dash"], done := 0, times := 1) -> void:
	prompt.present(LessonPrompt.Content.new(actions, text_key, done, times))


func _present_for(seconds: float) -> void:
	prompt.present(LessonPrompt.Content.new([&"spell"], "KEYS_SPELL", 0, 1, seconds))


func _settle() -> void:
	await wait_seconds(LessonPrompt.SLIDE_SECONDS + 0.1)


func test_the_keys_come_from_the_input_map(
	params: Array = use_parameters([
		[MOVE, ["W", "A", "S", "D"], ["left_stick"]],
		[[&"dash"], ["KEY_SPACE"], ["A"]],
		[[&"slash"], ["mouse_left"], ["X"]],
		[[&"throw"], ["mouse_right"], ["Y"]],
		[[&"special"], ["R"], ["RB"]],
		[[&"spell"], ["Q"], ["B"]],
	])
) -> void:
	var actions: Array[StringName] = []
	actions.assign(params[0])
	var keys := KeyPicture.new()
	add_child_autofree(keys)
	keys.show_keys(actions, false)
	assert_eq(keys.names, params[1])
	keys.show_keys(actions, true)
	assert_eq(keys.names, params[2])
	assert_eq(keys.get_child_count(), 1, "the old picture is gone at once")


func test_a_key_that_was_changed_is_shown_as_it_is_now() -> void:
	var before := InputMap.action_get_events(&"dash")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F
	InputMap.action_erase_events(&"dash")
	InputMap.action_add_event(&"dash", key)
	_present("LESSON_DASH")
	assert_eq(prompt.keys.names, ["F"])
	InputMap.action_erase_events(&"dash")
	for event in before:
		InputMap.action_add_event(&"dash", event)


func test_the_picture_changes_at_once_with_the_device() -> void:
	_present("LESSON_DASH")
	assert_eq(prompt.keys.names, ["KEY_SPACE"])
	_take_pad()
	assert_eq(prompt.keys.names, ["A"])
	_take_mouse()
	assert_eq(prompt.keys.names, ["KEY_SPACE"])


func test_a_player_who_came_with_a_gamepad_sees_its_buttons_first() -> void:
	_take_pad()
	_present("LESSON_DASH")
	assert_eq(prompt.keys.names, ["A"])


func test_a_held_key_lights_up() -> void:
	_present("LESSON_DASH")
	var key: CanvasItem = prompt.keys.keys[0]
	Input.action_press(&"dash")
	await wait_process_frames(2)
	assert_eq(key.modulate, KeyPicture.HELD)
	Input.action_release(&"dash")
	await wait_process_frames(2)
	assert_eq(key.modulate, Color.WHITE)


func test_gems_show_how_far_a_repeated_deed_is() -> void:
	_present("LESSON_WALK", MOVE)
	assert_false(prompt.gems.visible, "once is enough here")
	_present("LESSON_DODGE", [&"dash"], 1, 3)
	assert_true(prompt.gems.visible)
	assert_eq([prompt.gems.amount, prompt.gems.available], [1, 3])
	_present("LESSON_DODGE", [&"dash"], 2, 3)
	assert_eq(prompt.gems.amount, 2)


func test_it_stays_as_long_as_the_lesson_lasts() -> void:
	_present("LESSON_WALK", MOVE)
	await wait_seconds(1.5)
	assert_true(prompt.visible)
	assert_eq(prompt.position.y, LessonPrompt.REST)


func test_a_passed_lesson_shines_and_leaves() -> void:
	_present("LESSON_DODGE", [&"dash"], 2, 3)
	await _settle()
	prompt.celebrate()
	assert_eq(prompt.gems.amount, 3)
	assert_true(prompt.light.visible)
	assert_true(prompt.visible)
	await wait_seconds(LessonPrompt.SHINE_SECONDS + LessonPrompt.SLIDE_SECONDS + 0.2)
	assert_false(prompt.visible)
	assert_false(prompt.light.visible)


func test_the_next_lesson_waits_until_the_light_has_passed() -> void:
	_present("LESSON_WALK", MOVE)
	await _settle()
	prompt.celebrate()
	_present("LESSON_DASH", [&"dash"], 0, 2)
	assert_eq(prompt.text.text, "LESSON_WALK")
	_present("LESSON_DASH", [&"dash"], 1, 2)
	await wait_seconds(LessonPrompt.SHINE_SECONDS + LessonPrompt.SLIDE_SECONDS + 0.2)
	assert_true(prompt.visible)
	assert_eq(prompt.text.text, "LESSON_DASH")
	assert_eq(prompt.gems.amount, 1)


func test_dismissing_also_forgets_what_was_waiting() -> void:
	_present("LESSON_WALK", MOVE)
	prompt.celebrate()
	_present("LESSON_DASH")
	prompt.dismiss()
	await wait_seconds(LessonPrompt.SHINE_SECONDS + 2.0 * LessonPrompt.SLIDE_SECONDS + 0.3)
	assert_false(prompt.visible)


func test_a_prompt_can_leave_by_itself() -> void:
	_present_for(0.4)
	await wait_seconds(0.3)
	assert_true(prompt.visible)
	await wait_seconds(0.2 + 2.0 * LessonPrompt.SLIDE_SECONDS + 0.2)
	assert_false(prompt.visible)


func test_a_short_prompt_that_had_to_wait_leaves_as_well() -> void:
	_present("LESSON_WALK", MOVE)
	prompt.celebrate()
	_present_for(0.3)
	await wait_seconds(LessonPrompt.SHINE_SECONDS + LessonPrompt.SLIDE_SECONDS + 0.1)
	assert_true(prompt.visible)
	await wait_seconds(0.3 + 2.0 * LessonPrompt.SLIDE_SECONDS + 0.2)
	assert_false(prompt.visible)


func test_a_lesson_after_a_short_prompt_is_not_taken_away() -> void:
	_present_for(0.3)
	_present("LESSON_WALK", MOVE)
	await wait_seconds(0.3 + 2.0 * LessonPrompt.SLIDE_SECONDS + 0.2)
	assert_true(prompt.visible)


## It leaves the knight in the middle, the fight and the seals below alone.
func test_every_lesson_fits_above_the_fight_in_every_language_and_device(
	is_pad: bool = use_parameters([false, true])
) -> void:
	if is_pad:
		_take_pad()
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		for lesson in LESSONS:
			var actions: Array[StringName] = [&"dash"]
			_present(lesson, MOVE if lesson == "LESSON_WALK" else actions, 1, 3)
			await _settle()
			await wait_process_frames(2)
			var board := prompt.board.get_global_rect()
			var what := "%s in %s" % [lesson, language]
			assert_almost_eq(board.get_center().x, SCREEN.x / 2.0, 1.0, what)
			assert_lte(board.size.x, 900.0, what)
			assert_lte(board.end.y, 215.0, what)
			assert_lte(prompt.text.get_line_count(), 2, what)
			assert_ne(tr(lesson), lesson)
			for part: Control in [prompt.text, prompt.keys, prompt.gems]:
				assert_true(board.encloses(part.get_global_rect()), what)
