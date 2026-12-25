extends GutTest
## Everything there is to win can be read, with keys alone, and tells how to get it.

const SCREEN := Vector2(1920, 1080)
const GENERAL := 4
const PISTOL := 5

var screen: AchievementsScreen

var _language := TranslationServer.get_locale()


func before_each() -> void:
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	screen = load("res://game/menu/achievements_screen.tscn").instantiate()
	picture.add_child(screen)


func after_each() -> void:
	TranslationServer.set_locale(_language)


func _focus() -> Control:
	return screen.get_viewport().gui_get_focus_owner()


func _press(action: StringName) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = is_pressed
		screen.get_viewport().push_input(event)
	await wait_process_frames(1)


func _texts() -> Array:
	return screen.get_node("%Content").find_children("*", "Label", true, false).map(
		func(label: Label) -> String: return label.text)


func _count_on(tab: int) -> String:
	return (screen.get_node("%Tabs").get_child(tab).find_children("*", "Label", true, false)[0] as Label).text


func _halfway() -> Progress:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.first(), 2)
	progress.advance(GoalCatalog.find(GoalCatalog.UNTOUCHED_ROOMS), 4)
	progress.advance(GoalCatalog.find(GoalCatalog.GOLEM_FLAWLESS), 1)
	return progress


func test_a_chapter_shows_what_its_levels_and_its_goals_open() -> void:
	screen.open_for(_halfway())
	var texts := _texts()
	for level in range(1, Difficulty.HIGHEST + 1):
		assert_has(texts, Keepsake.name_key(LevelRewards.of(ChapterCatalog.FADING_CATHEDRAL, level)))
		assert_has(texts, tr("LEVEL_NUMBER") % level)
	assert_eq(texts.count("REWARD_WON"), 2)
	assert_eq(texts.count("REWARD_NEXT"), 1)
	assert_eq(texts.count("LOCKED"), 2)
	for text: String in ["GOAL_GOLEM_FLAWLESS", "1 / 1", "BOON_SPECIAL_FIRE", "GOAL_UNTOUCHED_ROOMS", "4 / 10"]:
		assert_has(texts, text)
	assert_does_not_have(texts, "GOAL_KING_FLAWLESS")
	assert_eq(_count_on(0), "3 / 7")


func test_nothing_is_next_in_a_chapter_that_is_still_closed() -> void:
	screen.open_for(Progress.new())
	screen.turn_to(3)
	assert_eq(_texts().count("LOCKED"), 5)


func test_general_goals_have_a_page_of_their_own() -> void:
	screen.open_for(_halfway())
	screen.turn_to(GENERAL)
	var texts := _texts()
	for goal in GoalCatalog.all():
		var stands_on_the_way := not LevelRewards.chapter_of(goal.unlocks).is_empty()
		assert_eq(GoalRow.key_of(goal) in texts, goal.chapter.is_empty() and not stands_on_the_way, goal.id)
	assert_eq(_count_on(GENERAL), "0 / 11", "echo and whip belong to their chapters")


func test_the_pistol_tells_which_parts_are_missing() -> void:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.first(), 3)
	screen.open_for(progress)
	screen.turn_to(PISTOL)
	assert_eq(_count_on(PISTOL), "1 / 4")
	var texts := _texts()
	assert_eq(texts.count("REWARD_WON"), 1)
	assert_eq(texts.count("LOCKED"), 3)
	assert_has(texts, "SWORD_ANTIQUE_PISTOL_WAY")
	assert_has(texts, tr("WAY_LEVEL") % [tr("CHAPTER_BROKEN_PALACE"), 3])
	screen.open_for(Progress.complete())
	screen.turn_to(PISTOL)
	assert_has(_texts(), "SWORD_ANTIQUE_PISTOL_READY")


func test_the_keys_turn_the_pages_and_lead_back() -> void:
	screen.open_for(Progress.new())
	assert_eq(_focus(), screen.get_node("%Tabs").get_child(0))
	await _press(&"ui_right")
	assert_eq(screen.page, 1)
	await _press(&"ui_down")
	assert_eq(_focus(), screen.get_node("%Back"))
	assert_eq(screen.page, 1, "the page stays")
	await _press(&"ui_up")
	assert_eq(_focus(), screen.get_node("%Tabs").get_child(1))
	await _press(&"ui_left")
	await _press(&"ui_left")
	assert_eq(screen.page, PISTOL, "the pages go round")
	await _press(&"ui_cancel")
	assert_false(screen.visible)


func test_a_click_on_a_tab_turns_to_its_page() -> void:
	screen.open_for(Progress.new())
	await wait_process_frames(3)
	var tab: Control = screen.get_node("%Tabs").get_child(2)
	for is_pressed: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = is_pressed
		click.position = tab.get_global_rect().get_center()
		screen.get_viewport().push_input(click)
	assert_eq(screen.page, 2)


func test_every_page_fits_on_every_visit() -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		for progress: Progress in [Progress.new(), _halfway(), Progress.complete()]:
			screen.open_for(progress)
			var tabs_at := 0.0
			for page in PISTOL + 1:
				screen.turn_to(page)
				await wait_process_frames(3)
				var what := "page %d in %s" % [page, language]
				var column: Control = screen.get_node("Center/Column")
				assert_lte(column.size.x, SCREEN.x - 80.0, what)
				assert_lte(column.size.y, SCREEN.y - 10.0, what)
				var tabs: Control = screen.get_node("%Tabs")
				if page > 0:
					assert_almost_eq(tabs.global_position.y, tabs_at, 1.0, what + " jumps")
				tabs_at = tabs.global_position.y
			screen.close()


func test_every_word_is_known() -> void:
	var ids: Array[StringName] = [LevelRewards.PISTOL]
	ids.append_array(LevelRewards.PARTS)
	ids.append_array(Progress.LOOKS)
	for item in ItemCatalog.all():
		ids.append(item.id)
	for goal in GoalCatalog.all():
		ids.append(goal.unlocks)
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		for id in ids:
			assert_ne(tr(Keepsake.name_key(id)), Keepsake.name_key(id))
			assert_ne(tr(Keepsake.effect_key(id)), Keepsake.effect_key(id))
		for goal in GoalCatalog.all():
			assert_ne(tr(GoalRow.key_of(goal)), GoalRow.key_of(goal))
		for key: String in ["LOOK_USUAL", "MENU_ACHIEVEMENTS", "ACHIEVEMENTS_GENERAL", "REWARD_WON", "REWARD_NEXT"]:
			assert_ne(tr(key), key)


func test_the_main_menu_opens_it() -> void:
	var menu: MainMenu = load("res://game/menu/main_menu.tscn").instantiate()
	var store := FakeProgressStore.new()
	store.progress = _halfway()
	menu.progress_store = store
	add_child_autofree(menu)
	var button: Button = menu.get_node("%Achievements")
	button.grab_focus()
	button.pressed.emit()
	var opened: AchievementsScreen = menu.get_node("AchievementsScreen")
	assert_true(opened.visible)
	opened.close()
	assert_eq(get_viewport().gui_get_focus_owner(), button)
