extends GutTest
## Every menu is reached, used and left with a gamepad alone. The events are those of a real one.

const D := JOY_BUTTON_DPAD_DOWN
const U := JOY_BUTTON_DPAD_UP
const L := JOY_BUTTON_DPAD_LEFT
const R := JOY_BUTTON_DPAD_RIGHT
const A := JOY_BUTTON_A
const B := JOY_BUTTON_B

var _run: RunSession


func before_each() -> void:
	_run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new([3, 5, 8, 1]))


func after_each() -> void:
	get_tree().paused = false
	Preferences.settings.music_volume = Settings.LOUDEST
	Pointer._input(InputEventMouseMotion.new())


func _add(path: String) -> Node:
	var screen: Node = load(path).instantiate()
	add_child_autofree(screen)
	return screen


## Screens that open by themselves hear nothing in their first moment.
func _wait_until_choices_count() -> void:
	await wait_seconds(LatePress.GRACE_SECONDS + 0.05)


func _press(buttons: Array) -> void:
	# What has just opened finds its place first.
	await wait_process_frames(2)
	for button: JoyButton in buttons:
		for is_pressed: bool in [true, false]:
			var event := InputEventJoypadButton.new()
			event.button_index = button
			event.pressed = is_pressed
			Input.parse_input_event(event)
			Input.flush_buffered_events()
		await get_tree().process_frame


## The stick reports every little way it moves.
func _push_stick(axis: JoyAxis, to: float) -> void:
	for share: float in [0.3, 0.6, 0.7, 0.8, 0.9, 1.0, 1.0, 0.4, 0.0]:
		var event := InputEventJoypadMotion.new()
		event.axis = axis
		event.axis_value = to * share
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await get_tree().process_frame


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _menu(progress := Progress.complete()) -> MainMenu:
	var store := MemoryProgressStore.new()
	store.save_progress(progress)
	var menu: MainMenu = load(MainMenu.PATH).instantiate()
	menu.progress_store = store
	menu.run_chosen.connect(func(_chapter: StringName, _level: int) -> void: pass)
	add_child_autofree(menu)
	menu.run_chosen.disconnect(menu._begin)
	return menu


func test_every_screen_of_the_main_menu_opens_and_closes(
	params: Array = use_parameters([
		["ChapterScreen", 0], ["CandleScreen", 1], ["AchievementsScreen", 2], ["HowToPlayScreen", 3], ["SettingsScreen", 4]])
) -> void:
	var menu := _menu()
	for i: int in params[1]:
		await _press([D])
	var before := _focus()
	for visit in 2:
		await _press([A])
		var screen: MenuScreen = menu.get_node(params[0])
		assert_true(screen.visible)
		assert_true(screen.is_ancestor_of(_focus()), "something in it is chosen")
		await _press([B])
		assert_false(screen.visible)
		assert_eq(_focus(), before)


func test_a_level_is_chosen_and_the_chapter_begins() -> void:
	var menu := _menu()
	watch_signals(menu)
	await _press([A, R, D, D, A])
	assert_signal_emitted_with_parameters(menu, "run_chosen", [ChapterCatalog.FROZEN_RAMPARTS, 3])


func test_the_way_back_from_the_chapters_can_be_seen_and_chosen() -> void:
	var menu := _menu()
	await _press([A, L, L])
	assert_eq(_focus(), menu.get_node("ChapterScreen/%Back"))
	await _press([A])
	assert_false((menu.get_node("ChapterScreen") as CanvasLayer).visible)


func test_the_achievements_are_leafed_through() -> void:
	var menu := _menu()
	await _press([D, D, A, R, R])
	var screen: AchievementsScreen = menu.get_node("AchievementsScreen")
	assert_eq(screen.page, 2)
	await _press([D, A])
	assert_false(screen.visible, "the way back stands below")


func test_a_candle_is_lit() -> void:
	var progress := Progress.new()
	progress.earn_wax(500)
	var menu := _menu(progress)
	await _press([D, A])
	var screen: CandleScreen = menu.get_node("CandleScreen")
	watch_signals(screen)
	await _press([A])
	assert_signal_emitted(screen, "lit")
	await _press([D, D, A])
	assert_false(screen.visible, "the way back stands below")


func test_one_push_of_the_stick_is_one_step() -> void:
	var settings: SettingsScreen = _add("res://game/menu/settings_screen.tscn")
	settings.open()
	await _push_stick(JOY_AXIS_LEFT_Y, 1.0)
	assert_eq(_focus(), settings.get_node("%Rows").get_child(SettingsScreen.MUSIC_ROW))
	await _push_stick(JOY_AXIS_LEFT_X, -1.0)
	assert_eq(Preferences.settings.music_volume, Settings.LOUDEST - 1)
	settings.close()
	var guide: HowToPlayScreen = _add("res://game/menu/how_to_play_screen.tscn")
	guide.open()
	await _push_stick(JOY_AXIS_LEFT_X, 1.0)
	assert_eq(guide.page, 1)
	guide.close()
	var chapters: ChapterScreen = _add("res://game/menu/chapter_screen.tscn")
	chapters.open_for(Progress.complete())
	await _push_stick(JOY_AXIS_LEFT_Y, 1.0)
	assert_eq((chapters.get_node("%Levels") as LevelRow).level, Difficulty.HIGHEST - 1)


func test_the_weapon_and_the_armour_are_chosen() -> void:
	var screen: SwordSelectScreen = _add("res://game/swords/sword_select_screen.tscn")
	watch_signals(screen)
	screen.open(Run.SWORDS, Progress.complete())
	await _press([R, D])
	assert_true((screen.get_node("%Looks") as Control).is_ancestor_of(_focus()))
	await _press([R, A])
	assert_signal_emitted(screen, "look_chosen")
	await _press([D])
	assert_eq(_focus(), screen.get_node("%Back"))
	await _press([A])
	assert_signal_emit_count(screen, "cancelled", 1)
	await _press([B])
	assert_signal_emit_count(screen, "cancelled", 2)
	await _press([U, U, A])
	assert_signal_emitted(screen, "chosen")


func test_without_armour_the_way_back_stands_below_the_weapons() -> void:
	var screen: SwordSelectScreen = _add("res://game/swords/sword_select_screen.tscn")
	screen.open(Run.SWORDS, Progress.new())
	await _press([D])
	assert_eq(_focus(), screen.get_node("%Back"))
	await _press([U])
	assert_eq(_focus(), screen.get_node("%Cards").get_child(0))


func test_the_shop_sells_and_lets_go() -> void:
	var screen: ShopScreen = _add("res://game/shop/shop_screen.tscn")
	watch_signals(screen)
	_run.wallet.earn(100000)
	screen.open(Shop.new(_run.wallet, _run.hearts, _run.inventory, ScriptedRandom.new([2, 7]), 1.5), _run.wallet, true)
	await _wait_until_choices_count()
	await _press([U, A])
	assert_signal_emitted(screen, "item_bought")
	assert_not_null(_focus())
	await _press([D, R, R, R, A])
	assert_signal_emitted(screen, "left")


func test_a_reward_and_a_gift_are_taken() -> void:
	var reward: RewardScreen = _add("res://game/shop/reward_screen.tscn")
	watch_signals(reward)
	reward.open(Reward.new(_run.wallet, _run.inventory, ScriptedRandom.new([4, 6])))
	await _wait_until_choices_count()
	await _press([R, A])
	assert_signal_emitted_with_parameters(reward, "chosen", [1])
	var gift: BoonScreen = _add("res://game/shop/boon_screen.tscn")
	watch_signals(gift)
	var options: Array[Boon] = [BoonCatalog.find(&"dash_ice"), BoonCatalog.find(&"dash_fire"), BoonCatalog.find(&"shadow_step")]
	gift.open(options, BoonSet.new())
	await _wait_until_choices_count()
	await _press([R, R, A])
	assert_signal_emitted_with_parameters(gift, "chosen", [2])


func test_the_pause_leads_everywhere_and_back() -> void:
	var screen: PauseScreen = _add("res://game/menu/pause_screen.tscn")
	watch_signals(screen)
	screen.open()
	await _press([D, A])
	assert_true((screen.get_node("SettingsScreen") as CanvasLayer).visible)
	await _press([B, D, A])
	assert_true((screen.get_node("HowToPlayScreen") as CanvasLayer).visible)
	await _press([B, D, A, B])
	assert_true(screen.visible, "back from the question")
	await _press([JOY_BUTTON_START])
	assert_false(screen.visible)
	screen.open()
	await _press([U, A, D, A])
	assert_signal_emitted(screen, "menu_requested")


func test_the_end_leads_to_the_candles_and_on() -> void:
	var tracker := ProgressTracker.new(_run, Progress.new(), FakeProgressStore.new())
	tracker.progress.earn_wax(20)
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	watch_signals(screen)
	screen.show_result(_run, tracker)
	await _wait_until_choices_count()
	await _press([R, A])
	assert_true((screen.get_node("CandleScreen") as CanvasLayer).visible)
	await _press([B, R, A])
	assert_signal_emitted(screen, "sword_change_requested")
	await _press([R, A])
	assert_signal_emitted(screen, "menu_requested")
