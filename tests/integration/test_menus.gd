extends GutTest
## The menus are usable with keys alone, fit the screen and do what they say.

const SCREEN := Vector2(1920, 1080)
const SETTINGS := "res://game/menu/settings_screen.tscn"
const HOW_TO := "res://game/menu/how_to_play_screen.tscn"
const PAUSE := "res://game/menu/pause_screen.tscn"

var _language := TranslationServer.get_locale()


func after_each() -> void:
	get_tree().paused = false
	Preferences.settings.language = "tr" if _language.begins_with("tr") else "en"
	Preferences.settings.music_volume = Settings.LOUDEST
	Preferences.settings.shake = Settings.Shake.FULL
	TranslationServer.set_locale(_language)


func _add(path: String) -> CanvasLayer:
	var screen: CanvasLayer = load(path).instantiate()
	add_child_autofree(screen)
	return screen


func _press(action: StringName) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = is_pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	await get_tree().process_frame


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _assert_fits(screen: CanvasLayer, what: String) -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		await wait_process_frames(3)
		var needed := (screen.get_node("Center") as Control).get_combined_minimum_size()
		assert_lte(needed.x, SCREEN.x - 80.0, "%s in %s" % [what, language])
		assert_lte(needed.y, SCREEN.y - 20.0, "%s in %s" % [what, language])


func test_the_settings_fit() -> void:
	var screen: SettingsScreen = _add(SETTINGS)
	screen.open()
	await _assert_fits(screen, "settings")


func test_every_page_of_the_guide_fits() -> void:
	var screen: HowToPlayScreen = _add(HOW_TO)
	screen.open()
	for page in HowToPlayScreen.PAGES.size():
		screen.turn_to(page)
		await _assert_fits(screen, "page %d" % page)


func test_every_text_of_the_guide_is_known() -> void:
	for page in HowToPlayScreen.PAGES:
		assert_ne(tr(page), page)
	for action in HowToPlayScreen.ACTIONS:
		for key: String in ["KEYS_" + action, "KEYS_%s_MOUSE" % action, "KEYS_%s_PAD" % action]:
			assert_ne(tr(key), key)
	for tips: Dictionary in HowToPlayScreen.TIPS.values():
		for tip: String in tips:
			assert_ne(tr(tip), tip)


func test_the_guide_tells_of_the_gifts_and_of_the_candles() -> void:
	var tips: Dictionary = HowToPlayScreen.TIPS[HowToPlayScreen.PAGES.find("MENU_CANDLES")]
	assert_eq(tips.keys(), ["TIP_GIFTS", "TIP_PAIR", "TIP_WAX", "TIP_CANDLES"])


func test_pages_turn_and_stop_at_the_ends() -> void:
	var screen: HowToPlayScreen = _add(HOW_TO)
	screen.open()
	await _press(&"ui_left")
	assert_eq(screen.page, 0)
	await _press(&"ui_right")
	assert_eq(screen.page, 1)
	for turn in HowToPlayScreen.PAGES.size():
		await _press(&"ui_right")
	assert_eq(screen.page, HowToPlayScreen.PAGES.size() - 1)


func test_settings_change_with_left_and_right_and_stop_at_the_ends() -> void:
	var screen: SettingsScreen = _add(SETTINGS)
	screen.open()
	(screen.get_node("%Rows").get_child(SettingsScreen.MUSIC_ROW) as Control).grab_focus()
	await _press(&"ui_right")
	assert_eq(Preferences.settings.music_volume, Settings.LOUDEST)
	await _press(&"ui_left")
	assert_eq(Preferences.settings.music_volume, Settings.LOUDEST - 1)


func test_accepting_a_setting_goes_round() -> void:
	var screen: SettingsScreen = _add(SETTINGS)
	screen.open()
	var row: SettingRow = screen.get_node("%Rows").get_child(SettingsScreen.SHAKE_ROW)
	row.pressed.emit()
	assert_eq(Preferences.settings.shake, Settings.Shake.OFF)
	row.pressed.emit()
	assert_eq(Preferences.settings.shake, Settings.Shake.LITTLE)


func test_the_language_is_changed_on_the_spot() -> void:
	Preferences.settings.language = "tr"
	var screen: SettingsScreen = _add(SETTINGS)
	screen.open()
	(screen.get_node("%Rows").get_child(0) as SettingRow).pressed.emit()
	assert_eq(TranslationServer.get_locale(), "en")


func test_a_menu_keeps_the_focus_to_itself(path: String = use_parameters([SETTINGS, HOW_TO, PAUSE])) -> void:
	var outside := Button.new()
	add_child_autofree(outside)
	outside.grab_focus()
	var screen: MenuScreen = _add(path)
	screen.open()
	for action: StringName in [&"ui_down", &"ui_down", &"ui_up", &"ui_focus_next", &"ui_focus_prev", &"ui_up"]:
		await _press(action)
		assert_true(screen.is_ancestor_of(_focus()), String(action))
	screen.close()
	assert_eq(_focus(), outside, "it gives the focus back")


func test_cancel_closes_a_menu(path: String = use_parameters([SETTINGS, HOW_TO, PAUSE])) -> void:
	var screen: MenuScreen = _add(path)
	screen.open()
	watch_signals(screen)
	await _press(&"ui_cancel")
	assert_false(screen.visible)
	assert_signal_emit_count(screen, "closed", 1)


func test_pausing_stops_the_game_until_it_is_closed() -> void:
	var screen: PauseScreen = _add(PAUSE)
	screen.open()
	assert_true(get_tree().paused)
	screen.close()
	assert_false(get_tree().paused)


func test_what_ends_the_run_asks_first(
	params: Array = use_parameters([["Restart", "restart_requested"], ["MainMenu", "menu_requested"]])
) -> void:
	var screen: PauseScreen = _add(PAUSE)
	watch_signals(screen)
	screen.open()
	screen.get_node("%" + params[0]).pressed.emit()
	assert_signal_not_emitted(screen, params[1])
	screen.get_node("%No").pressed.emit()
	assert_signal_not_emitted(screen, params[1])
	assert_true(screen.visible)
	screen.get_node("%" + params[0]).pressed.emit()
	screen.get_node("%Yes").pressed.emit()
	assert_signal_emit_count(screen, params[1], 1)
	assert_false(get_tree().paused)


func test_cancel_goes_back_one_step_at_a_time() -> void:
	var screen: PauseScreen = _add(PAUSE)
	screen.open()
	screen.get_node("%Settings").pressed.emit()
	await _press(&"ui_cancel")
	assert_true(screen.visible, "only the settings are gone")
	assert_true(get_tree().paused)
	screen.get_node("%Restart").pressed.emit()
	await _press(&"ui_cancel")
	assert_true(screen.visible, "only the question is gone")
	await _press(&"ui_cancel")
	assert_false(screen.visible)


func test_the_main_menu_tells_which_version_is_played() -> void:
	var menu: MainMenu = load("res://game/menu/main_menu.tscn").instantiate()
	add_child_autofree(menu)
	var version: String = ProjectSettings.get_setting("application/config/version")
	assert_ne(version, "")
	assert_eq((menu.get_node("%Version") as Label).text, "v" + version)


func test_the_main_menu_starts_with_start() -> void:
	var menu: MainMenu = load("res://game/menu/main_menu.tscn").instantiate()
	add_child_autofree(menu)
	await wait_process_frames(2)
	assert_eq(_focus(), menu.get_node("%Start"))
	menu.get_node("%Settings").grab_focus()
	menu.get_node("%Settings").pressed.emit()
	assert_true(menu.get_node("SettingsScreen").visible)
	await _press(&"ui_cancel")
	assert_eq(_focus(), menu.get_node("%Settings"))


func test_the_main_menu_shows_a_picture_that_covers_every_screen(
	size: Vector2i = use_parameters([Vector2i(1920, 1080), Vector2i(1728, 1117), Vector2i(2560, 1080)])
) -> void:
	var screen := SubViewport.new()
	screen.size = size
	add_child_autofree(screen)
	var menu: MainMenu = load("res://game/menu/main_menu.tscn").instantiate()
	screen.add_child(menu)
	await wait_process_frames(2)
	assert_eq(menu.find_children("*", "CharacterModel", true, false).size(), 0)
	var picture: TextureRect = menu.get_node("%Picture")
	assert_true(picture.get_global_rect().encloses(Rect2(Vector2.ZERO, size)))
	assert_eq(picture.stretch_mode, TextureRect.STRETCH_KEEP_ASPECT_COVERED)


func test_slow_motion_goes_on_where_the_pause_cut_it() -> void:
	var time := TimeControl.new()
	add_child_autofree(time)
	time.slow(0.3, 0.5)
	get_tree().paused = true
	OS.delay_msec(400)
	assert_eq(Engine.time_scale, 1.0, "menus run at full speed")
	get_tree().paused = false
	assert_eq(Engine.time_scale, 0.5)
	OS.delay_msec(320)
	time._process(0.0)
	assert_eq(Engine.time_scale, 1.0)


func test_the_run_can_be_paused_and_not_after_its_end() -> void:
	Run._sword = Run.SWORDS[0]
	var run: Run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	await _press(&"pause")
	assert_true(get_tree().paused)
	await _press(&"pause")
	assert_false(get_tree().paused)
	run.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_true(get_tree().paused, "the player looked away")
	run._pause_screen.close()
	run._end_screen.show()
	await _press(&"pause")
	assert_false(get_tree().paused)
	Run._sword = null


func test_nothing_can_be_paused_while_a_sword_is_chosen() -> void:
	Run._sword = null
	Run._is_changing_sword = true
	var run: Run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	await _press(&"pause")
	assert_false(get_tree().paused)


func test_the_shop_speaks_the_new_language_at_once() -> void:
	TranslationServer.set_locale("tr")
	var run := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	var shop: ShopScreen = _add("res://game/shop/shop_screen.tscn")
	shop.open(Shop.new(run.wallet, run.hearts, run.inventory, ScriptedRandom.new(), 1.0), run.wallet)
	TranslationServer.set_locale("en")
	await wait_process_frames(2)
	assert_string_starts_with(shop.get_node("%Reroll").text, "Refresh")


## The prologue lies behind them.
func _open_chapters(progress: Progress) -> ChapterScreen:
	progress.remember_seen(Story.PROLOGUE)
	var store := FakeProgressStore.new()
	store.progress = progress
	var menu: MainMenu = load("res://game/menu/main_menu.tscn").instantiate()
	menu.progress_store = store
	add_child_autofree(menu)
	menu.get_node("%Start").pressed.emit()
	return menu.get_node("ChapterScreen")


## Nothing that is chosen here begins a real run.
func _stay(screen: ChapterScreen) -> void:
	var menu: MainMenu = screen.get_parent()
	menu.run_chosen.disconnect(menu._begin)


func _chapter_cards(screen: ChapterScreen) -> Array:
	return screen.get_node("%Cards").get_children()


func test_the_second_chapter_is_shown_but_locked_until_the_golem_falls() -> void:
	var screen := _open_chapters(Progress.new())
	assert_true(screen.visible)
	assert_eq(_focus(), _chapter_cards(screen)[0])
	assert_false(_chapter_cards(screen)[0].disabled)
	assert_true(_chapter_cards(screen)[1].disabled)
	assert_eq(_chapter_cards(screen)[1].get_node("%Effect").text, "GOAL_BOSS_SLAIN")
	await _assert_fits(screen, "chapters")


func test_the_palace_waits_until_the_sage_is_beaten() -> void:
	var progress := Progress.new()
	var palace: ItemCard = _chapter_cards(_open_chapters(progress)).back()
	assert_true(palace.disabled)
	assert_eq(palace.get_node("%Name").text, "CHAPTER_BROKEN_PALACE")
	assert_eq(palace.get_node("%Effect").text, "BEAT_SHADOW_SAGE")
	assert_ne(tr("BEAT_SHADOW_SAGE"), "BEAT_SHADOW_SAGE")
	progress.beat_level(ChapterCatalog.find(ChapterCatalog.SUNKEN_LIBRARY), 1)
	palace = _chapter_cards(_open_chapters(progress)).back()
	assert_false(palace.disabled)
	assert_eq(palace.get_node("%Effect").text, "CHAPTER_BROKEN_PALACE_STORY")


func test_an_open_chapter_can_be_chosen_with_the_keys() -> void:
	var screen := _open_chapters(Progress.complete())
	watch_signals(screen)
	_stay(screen)
	await _press(&"ui_right")
	assert_eq(_focus(), _chapter_cards(screen)[1])
	_chapter_cards(screen)[1].pressed.emit()
	assert_signal_emitted_with_parameters(screen, "chosen", [ChapterCatalog.FROZEN_RAMPARTS, Difficulty.HIGHEST])
	await _assert_fits(screen, "open chapters")


func test_the_chapters_can_be_left_again() -> void:
	var screen := _open_chapters(Progress.complete())
	await _press(&"ui_cancel")
	assert_false(screen.visible)
	assert_eq(_focus(), screen.get_parent().get_node("%Start"))
	screen.open_for(Progress.complete())
	assert_eq(_chapter_cards(screen).size(), Story.SUN_PIECES, "no card comes twice")


func test_a_run_plays_the_chosen_chapter() -> void:
	Run._sword = Run.SWORDS[0]
	Run._chapter = ChapterCatalog.FROZEN_RAMPARTS
	var run: Run = load("res://game/run/run.tscn").instantiate()
	var store := FakeProgressStore.new()
	run.progress_store = store
	add_child_autofree(run)
	assert_eq(run._session.chapter.id, ChapterCatalog.FROZEN_RAMPARTS)
	assert_true(store.progress.is_unlocked(&"daggers"))
	Run._sword = null
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func test_the_chapters_tell_how_much_of_the_sun_is_found() -> void:
	var screen := _open_chapters(Progress.complete())
	assert_eq((screen.get_node("%Pieces") as Label).text, tr("SUN_PIECES") % [4, 4])


func _levels(screen: ChapterScreen) -> LevelRow:
	return screen.get_node("%Levels")


func test_the_highest_open_level_is_offered_first() -> void:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.first(), 2)
	var screen := _open_chapters(progress)
	assert_eq(_levels(screen).level, 3)
	assert_eq(_levels(screen).highest, 3)


func test_up_and_down_choose_among_the_open_levels() -> void:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.first(), 1)
	var screen := _open_chapters(progress)
	watch_signals(screen)
	_stay(screen)
	await _press(&"ui_up")
	assert_eq(_levels(screen).level, 2, "the third is not open yet")
	await _press(&"ui_down")
	assert_eq(_levels(screen).level, 1)
	await _press(&"ui_down")
	assert_eq(_levels(screen).level, 1)
	assert_eq(_focus(), _chapter_cards(screen)[0], "the card keeps the focus")
	_chapter_cards(screen)[0].pressed.emit()
	assert_signal_emitted_with_parameters(screen, "chosen", [ChapterCatalog.FADING_CATHEDRAL, 1])


func test_every_chapter_has_levels_of_its_own() -> void:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.first(), 3)
	progress.advance(GoalCatalog.find(GoalCatalog.BOSS_SLAIN), 1)
	var screen := _open_chapters(progress)
	await _press(&"ui_right")
	assert_eq(_levels(screen).level, 1)
	await _press(&"ui_left")
	assert_eq(_levels(screen).level, 4)


func test_a_locked_chapter_shows_no_levels() -> void:
	var screen := _open_chapters(Progress.new())
	assert_eq(_levels(screen).modulate.a, 1.0)
	await _press(&"ui_right")
	assert_eq(_levels(screen).modulate.a, 0.0)


func test_a_gem_chooses_its_level_but_never_a_locked_one() -> void:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.first(), 2)
	var screen := _open_chapters(progress)
	_levels(screen).asked_for.emit(2)
	assert_eq(_levels(screen).level, 2)
	_levels(screen).asked_for.emit(5)
	assert_eq(_levels(screen).level, 3)


func test_the_menu_starts_the_run_on_the_chosen_level() -> void:
	assert_eq(Run._level, 1)
	MainMenu.prepare_run(ChapterCatalog.FROZEN_RAMPARTS, 4)
	assert_eq(Run._chapter, ChapterCatalog.FROZEN_RAMPARTS)
	assert_eq(Run._level, 4)
	MainMenu.prepare_run(ChapterCatalog.FADING_CATHEDRAL, 1)


func test_every_level_says_what_is_new(language: String = use_parameters(["tr", "en"])) -> void:
	TranslationServer.set_locale(language)
	for level in range(1, Difficulty.HIGHEST + 1):
		var key := LevelRow.rule_key(level)
		assert_ne(tr(key), key)


func test_the_pause_tells_what_is_being_played() -> void:
	TranslationServer.set_locale("tr")
	var screen: PauseScreen = _add(PAUSE)
	var place: Label = screen.get_node("%Place")
	screen.open()
	assert_false(place.visible, "no run has begun yet")
	screen.close()
	screen.show_place(ChapterCatalog.first(), Difficulty.at(2))
	screen.open()
	assert_true(place.visible)
	assert_string_contains(place.text, tr("CHAPTER_FADING_CATHEDRAL"))
	assert_string_contains(place.text, tr("LEVEL_NUMBER") % 2)
	await _assert_fits(screen, "pause")
	TranslationServer.set_locale("en")
	await wait_process_frames(2)
	assert_string_contains(place.text, "Level 2", "the language changed while it was open")


func test_the_guide_tells_about_the_levels() -> void:
	assert_true(HowToPlayScreen.TIPS[2].has("TIP_LEVELS"))


func _menu_of(progress: Progress) -> MainMenu:
	var store := FakeProgressStore.new()
	store.progress = progress
	var menu: MainMenu = load("res://game/menu/main_menu.tscn").instantiate()
	menu.progress_store = store
	add_child_autofree(menu)
	menu.run_chosen.disconnect(menu._begin)
	watch_signals(menu)
	return menu


func test_the_first_start_leads_straight_into_the_prologue() -> void:
	var menu := _menu_of(Progress.new())
	menu.get_node("%Start").pressed.emit()
	assert_signal_emitted_with_parameters(menu, "run_chosen", [ChapterCatalog.CRYPT, 1])
	assert_false(menu.get_node("ChapterScreen").visible)


func test_whoever_played_before_chooses_a_chapter() -> void:
	var menu := _menu_of(Progress.complete())
	menu.get_node("%Start").pressed.emit()
	assert_signal_not_emitted(menu, "run_chosen")
	assert_true(menu.get_node("ChapterScreen").visible)
	menu.get_node("ChapterScreen/%Prologue").pressed.emit()
	assert_signal_emitted_with_parameters(menu, "run_chosen", [ChapterCatalog.CRYPT, 1])


func test_the_prologue_stands_before_the_first_chapter() -> void:
	var screen := _open_chapters(Progress.complete())
	var prologue: Button = screen.get_node("%Prologue")
	assert_eq(_focus(), _chapter_cards(screen)[0])
	await _press(&"ui_left")
	assert_eq(_focus(), prologue)
	assert_eq(_levels(screen).modulate.a, 0.0, "it has no levels")
	_levels(screen).asked_for.emit(2)
	assert_eq(_levels(screen).modulate.a, 0.0)
	await _press(&"ui_left")
	assert_eq(_focus(), screen.get_node("%Back"))
	await _press(&"ui_left")
	assert_eq(_focus(), _chapter_cards(screen).back())
	await _press(&"ui_right")
	await _press(&"ui_right")
	assert_eq(_focus(), prologue)
	await _press(&"ui_down")
	assert_eq(_focus(), _chapter_cards(screen)[0])
	assert_eq(_levels(screen).modulate.a, 1.0)


func test_the_mouse_lights_the_prologue_and_a_click_plays_it() -> void:
	var screen := _open_chapters(Progress.complete())
	_stay(screen)
	watch_signals(screen)
	var prologue: Button = screen.get_node("%Prologue")
	prologue.mouse_entered.emit()
	assert_eq(_focus(), prologue)
	prologue.pressed.emit()
	assert_signal_emitted(screen, "prologue_chosen")


func test_the_prologue_covers_nothing_on_every_visit() -> void:
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	var screen: ChapterScreen = load("res://game/menu/chapter_screen.tscn").instantiate()
	picture.add_child(screen)
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		screen.open_for(Progress.complete())
		await wait_process_frames(3)
		var prologue := (screen.get_node("%Prologue") as Control).get_global_rect()
		var cards := (screen.get_node("%Cards") as Control).get_global_rect()
		assert_true(Rect2(Vector2.ZERO, SCREEN).encloses(prologue), language)
		assert_false(prologue.intersects(cards), language)
		assert_almost_eq(prologue.position.x, cards.position.x, 1.0)
		for path: String in ["Center/Column/Title", "Center/Column/Ornament", "%Pieces"]:
			assert_lt(prologue.end.x, _left_of(screen.get_node(path)), "%s in %s" % [path, language])
		screen.close()
		await wait_process_frames(2)


## Where the letters begin, not the space around them.
func _left_of(control: Control) -> float:
	var label := control as Label
	if label == null:
		return control.get_global_rect().position.x
	var wide := label.get_theme_font("font").get_string_size(
		tr(label.text), HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
	return label.get_global_rect().get_center().x - wide / 2.0


func test_only_the_prologue_can_be_skipped() -> void:
	var screen: PauseScreen = _add(PAUSE)
	screen.open()
	var skip: Button = screen.get_node("%Skip")
	assert_false(skip.visible)
	screen.close()
	screen.offers_skip = true
	screen.open()
	assert_true(skip.visible)
	assert_eq(_focus(), screen.get_node("%Resume"))
	await _press(&"ui_down")
	assert_eq(_focus(), skip)
	await _press(&"ui_down")
	assert_eq(_focus(), screen.get_node("%Settings"))
	await _assert_fits(screen, "pause in the prologue")
	watch_signals(screen)
	skip.pressed.emit()
	assert_signal_emit_count(screen, "skip_requested", 1)
	assert_false(screen.visible, "nothing is lost, so nothing is asked")
	assert_false(get_tree().paused)


func test_the_focus_passes_over_a_skip_that_is_not_there() -> void:
	var screen: PauseScreen = _add(PAUSE)
	screen.open()
	await _press(&"ui_down")
	assert_eq(_focus(), screen.get_node("%Settings"))


func test_the_prologue_has_no_level() -> void:
	var screen: PauseScreen = _add(PAUSE)
	screen.offers_skip = true
	screen.show_place(ChapterCatalog.prologue(), Difficulty.at(1))
	assert_eq((screen.get_node("%Place") as Label).text, tr("CHAPTER_CRYPT"))


func test_the_pause_explains_every_power_of_this_run() -> void:
	var screen: PauseScreen = _add(PAUSE)
	var powers: Control = screen.get_node("%Powers")
	screen.open()
	assert_false(powers.visible, "there is none yet")
	screen.close()
	screen.show_powers([ItemCatalog.find(ItemCatalog.ECHO), ItemCatalog.find(ItemCatalog.ICE_CORE)])
	screen.open()
	assert_true(powers.visible)
	var texts := powers.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	for key: String in ["ITEM_ECHO", "ITEM_ECHO_EFFECT", "ITEM_ICE_CORE", "ITEM_ICE_CORE_EFFECT"]:
		assert_has(texts, key)


func _full_boons(count: int) -> Array[Boon]:
	return BoonCatalog.basic().slice(0, count - 4) + BoonCatalog.rare()


## Everything there is, and what a usual run brings.
func test_the_powers_fit_beside_the_choices(
	counts: Array = use_parameters([[ItemCatalog.all().size(), 7], [8, 4], [PowerList.FEW, 7]])
) -> void:
	var window := SubViewport.new()
	window.size = SCREEN
	add_child_autofree(window)
	var screen: PauseScreen = load(PAUSE).instantiate()
	window.add_child(screen)
	screen.show_powers(ItemCatalog.all().slice(-counts[0]), _full_boons(counts[1]))
	screen.open()
	var choices: Control = screen.get_node("%Choices")
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		await wait_process_frames(3)
		for side: String in ["%Powers", "%Gifts"]:
			var rows := screen.get_node(side).get_children()
			var place := (rows[0] as Control).get_global_rect().merge((rows[-1] as Control).get_global_rect())
			var what := "%s %s in %s" % [side, counts, language]
			assert_true(Rect2(Vector2.ZERO, SCREEN).grow(-10.0).encloses(place), "%s %s" % [what, place])
			assert_false(place.intersects(choices.get_global_rect()), "%s %s %s" % [what, place, choices.get_global_rect()])


func test_the_pause_explains_the_boons() -> void:
	var screen: PauseScreen = _add(PAUSE)
	var gifts: Control = screen.get_node("%Gifts")
	screen.show_powers([])
	screen.open()
	assert_false(gifts.visible, "there are none yet")
	screen.close()
	screen.show_powers([], [BoonCatalog.find(&"dash_fire")])
	screen.open()
	assert_true(gifts.visible)
	var texts := gifts.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	for key: String in ["BOON_DASH_FIRE", "BOON_DASH_FIRE_EFFECT"]:
		assert_has(texts, key)


## The button is heard although its screen has already made way for the next one.
func test_a_choice_is_heard_even_if_the_screen_is_gone() -> void:
	var screen: PauseScreen = _add(PAUSE)
	screen.open()
	await wait_process_frames(2)
	var button: Button = screen.get_node("%HowTo")
	button.pressed.connect(func() -> void: screen.get_parent().remove_child(screen), CONNECT_ONE_SHOT)
	watch_signals(ScreenBoard)
	button.grab_focus()
	button.pressed.emit()
	assert_signal_emitted_with_parameters(ScreenBoard, "played", [RunSounds.CONFIRM])
	screen.free()


func test_the_chosen_level_shows_what_it_brings() -> void:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.first(), 1)
	var screen := _open_chapters(progress)
	var texts := func() -> Array:
		return _levels(screen).get_child(1).find_children("*", "Label", true, false).map(
			func(label: Label) -> String: return label.text)
	assert_eq(texts.call(), ["LEVEL_REWARD", "BOON_EMBER_HEART"])
	await _press(&"ui_down")
	assert_eq(texts.call(), ["REWARD_WON", "ITEM_ECHO"])


func test_the_reward_covers_no_card(language: String = use_parameters(["tr", "en"])) -> void:
	TranslationServer.set_locale(language)
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	var screen: ChapterScreen = load("res://game/menu/chapter_screen.tscn").instantiate()
	picture.add_child(screen)
	screen.open_for(Progress.complete())
	for card: ItemCard in _chapter_cards(screen):
		card.grab_focus()
		for level in range(1, Difficulty.HIGHEST + 1):
			_levels(screen).asked_for.emit(level)
			await wait_process_frames(2)
			var row := _levels(screen).get_global_rect()
			assert_gte(row.position.y, card.get_global_rect().end.y)
			assert_lte(row.end.y, SCREEN.y - 10.0)
			assert_lte(row.size.x, SCREEN.x - 80.0)
