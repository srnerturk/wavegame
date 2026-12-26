extends GutTest
## Every screen fits on a full HD picture, whatever it has to show.

const SCREEN := Vector2(1920, 1080)

var run: RunSession
var tracker: ProgressTracker

var _language := TranslationServer.get_locale()


func before_each() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new([3, 5, 8, 1]))
	tracker = ProgressTracker.new(run, Progress.new(), FakeProgressStore.new())


func after_each() -> void:
	TranslationServer.set_locale(_language)


func _add(path: String) -> CanvasLayer:
	var screen: CanvasLayer = load(path).instantiate()
	add_child_autofree(screen)
	return screen


## On a picture of exactly this size, whatever the size of the test's own window.
func _add_to_picture(path: String) -> CanvasLayer:
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	var screen: CanvasLayer = load(path).instantiate()
	picture.add_child(screen)
	return screen


func _assert_fits(screen: CanvasLayer) -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		await wait_process_frames(3)
		var needed := (screen.get_node("Center") as Control).get_combined_minimum_size()
		assert_lte(needed.x, SCREEN.x - 80.0, language)
		assert_lte(needed.y, SCREEN.y - 20.0, language)


func test_the_shop_fits() -> void:
	var screen: ShopScreen = _add("res://game/shop/shop_screen.tscn")
	screen.open(Shop.new(run.wallet, run.hearts, run.inventory, ScriptedRandom.new([2, 7]), 1.5), run.wallet)
	await _assert_fits(screen)


func _assert_centred(screen: CanvasLayer) -> void:
	var column: Control = screen.get_node("Center/Column")
	var middle := column.get_global_rect().get_center()
	assert_almost_eq(middle, screen.get_viewport().get_visible_rect().get_center(), Vector2.ONE * 2.0)
	var cards: Control = screen.get_node("%Cards")
	assert_almost_eq(cards.get_global_rect().get_center().x, middle.x, 2.0)
	var first: Control = cards.get_child(0)
	var last: Control = cards.get_child(-1)
	assert_almost_eq(
		(first.get_global_rect().position.x + last.get_global_rect().end.x) / 2.0, middle.x, 2.0)


func test_the_shop_stays_in_the_middle_on_every_visit() -> void:
	var screen: ShopScreen = _add_to_picture("res://game/shop/shop_screen.tscn")
	for visit in 3:
		screen.open(Shop.new(run.wallet, run.hearts, run.inventory, ScriptedRandom.new([visit, 7]), 1.5), run.wallet)
		await wait_process_frames(3)
		_assert_centred(screen)
		screen.hide()
		await wait_process_frames(3)


func test_the_reward_stays_in_the_middle_on_every_visit() -> void:
	var screen: RewardScreen = _add_to_picture("res://game/shop/reward_screen.tscn")
	for visit in 3:
		screen.open(Reward.new(run.wallet, run.inventory, ScriptedRandom.new([visit, 6])))
		await wait_process_frames(3)
		_assert_centred(screen)
		screen._on_card_pressed(0)
		await wait_process_frames(3)


func test_the_reward_fits() -> void:
	var screen: RewardScreen = _add("res://game/shop/reward_screen.tscn")
	screen.open(Reward.new(run.wallet, run.inventory, ScriptedRandom.new([4, 6])))
	await _assert_fits(screen)


func test_the_swords_fit() -> void:
	var screen: SwordSelectScreen = _add("res://game/swords/sword_select_screen.tscn")
	screen.open(Run.SWORDS, Progress.new())
	await _assert_fits(screen)


func test_a_locked_sword_tells_how_to_open_it_and_cannot_be_taken() -> void:
	var progress := Progress.new()
	progress.advance(GoalCatalog.find(GoalCatalog.SLAYER), 640)
	var screen: SwordSelectScreen = _add("res://game/swords/sword_select_screen.tscn")
	screen.open(Run.SWORDS, progress)
	var cards := (screen.get_node("%Cards") as Control).get_children()
	assert_eq(cards.map(func(card: ItemCard) -> bool: return card.disabled), [false, true, true, true, true, true])
	var hammer: ItemCard = cards[2]
	assert_eq((hammer.get_node("%Effect") as Label).text, "GOAL_SLAYER")
	assert_eq((hammer.get_node("%Price") as Label).text, "640 / " + CountLabel.written(1000))
	assert_eq(((cards[1] as ItemCard).get_node("%Price") as Label).text, "LOCKED")


func test_every_sword_is_there_once_its_goal_is_reached() -> void:
	var screen: SwordSelectScreen = _add("res://game/swords/sword_select_screen.tscn")
	screen.open(Run.SWORDS, Progress.complete())
	for card: ItemCard in (screen.get_node("%Cards") as Control).get_children():
		assert_false(card.disabled)


func test_the_end_shows_a_picture_of_every_item() -> void:
	for item in ItemCatalog.all():
		run.inventory.add(item)
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	await _assert_fits(screen)
	var pictures := (screen.get_node("%Items") as Control).get_children().map(
		func(picture: TextureRect) -> Texture2D: return picture.texture)
	assert_eq(pictures.size(), ItemCatalog.all().size())
	assert_does_not_have(pictures, null)


func test_a_run_without_items_leaves_no_gap() -> void:
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	assert_false((screen.get_node("%Items") as Control).visible)
	assert_false((screen.get_node("%Unlocked") as Control).visible)


func test_the_end_shows_everything_opened_and_the_goals_to_come() -> void:
	for item in ItemCatalog.all():
		run.inventory.add(item)
	for goal in GoalCatalog.all().slice(0, 6):
		tracker._advance(goal.id, goal.target)
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	await _assert_fits(screen)
	assert_eq((screen.get_node("%Unlocked") as Control).get_child_count(), 6)
	assert_eq((screen.get_node("%Goals") as Control).get_child_count(), 3)


func test_the_shop_fits_with_two_ways_out() -> void:
	var screen: ShopScreen = _add("res://game/shop/shop_screen.tscn")
	var hard_way: Button = screen.get_node("%LeaveHard")
	watch_signals(screen)
	screen.open(Shop.new(run.wallet, run.hearts, run.inventory, ScriptedRandom.new([2, 7]), 1.5), run.wallet, true)
	await _assert_fits(screen)
	assert_true(hard_way.visible)
	hard_way.pressed.emit()
	assert_signal_emitted_with_parameters(screen, "left", [true])
	screen.open(Shop.new(run.wallet, run.hearts, run.inventory, ScriptedRandom.new([2, 7]), 1.5), run.wallet)
	assert_false(hard_way.visible)


func test_a_defeat_ends_with_a_line_of_the_story() -> void:
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	var line: Label = screen.get_node("%Line")
	assert_has(RunEndScreen.DEFEAT_LINES, line.text)
	assert_true(line.visible)
	for key in RunEndScreen.DEFEAT_LINES:
		assert_ne(tr(key), key)


func test_a_victory_counts_the_pieces_of_the_sun() -> void:
	run.skip_to_boss()
	run.add_enemy(1, EnemyCatalog.EMBER_GOLEM)
	run.tick(BossStages.CHANGE_SECONDS + 0.1)
	while not run.did_win:
		run._settle(run.fight.damage_enemies([1], 5000))
		run.tick(BossStages.CHANGE_SECONDS + 0.1)
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	assert_eq((screen.get_node("%Line") as Label).text, tr("SUN_PIECES") % [1, Story.SUN_PIECES])


func test_the_first_victory_tells_of_the_new_chapter() -> void:
	tracker._reach(GoalCatalog.BOSS_SLAIN)
	run._did_win = true
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	assert_string_contains((screen.get_node("%Opened") as Label).text, tr("CHAPTER_FROZEN_RAMPARTS"))
	await _assert_fits(screen)


func test_a_victory_tells_of_the_new_level() -> void:
	tracker._opened_level = 2
	tracker._reach(GoalCatalog.BOSS_SLAIN)
	run._did_win = true
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	assert_string_contains((screen.get_node("%Opened") as Label).text, tr("LEVEL_OPENED") % 2)
	await _assert_fits(screen)


func test_the_result_names_the_level_that_was_played() -> void:
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	assert_string_contains((screen.get_node("%Room") as Label).text, tr("LEVEL_NUMBER") % 1)
	assert_false((screen.get_node("%Opened") as Label).visible, "nothing was opened")


func _win(chapter: StringName, progress: Progress) -> RunEndScreen:
	run = RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(), ChapterCatalog.find(chapter))
	tracker = ProgressTracker.new(run, progress, FakeProgressStore.new())
	run._did_win = true
	run.ended.emit()
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	return screen


func test_the_end_of_the_story_has_a_screen_of_its_own() -> void:
	var progress := Progress.new()
	var screen := _win(ChapterCatalog.BROKEN_PALACE, progress)
	assert_eq((screen.get_node("%Title") as Label).text, "GAME_WON")
	var line := (screen.get_node("%Line") as Label).text
	assert_string_contains(line, tr("GAME_WON_LINE"))
	assert_string_contains(line, tr("SUN_PIECES") % [1, Story.SUN_PIECES])
	assert_string_contains((screen.get_node("%Room") as Label).text, tr("RUN_SLAIN_CROWNED_KING"))
	await _assert_fits(screen)
	screen = _win(ChapterCatalog.BROKEN_PALACE, progress)
	assert_eq((screen.get_node("%Title") as Label).text, "GAME_WON")
	assert_string_contains((screen.get_node("%Line") as Label).text, tr("GAME_WON_AGAIN"))
	await _assert_fits(screen)


func test_beating_the_sage_tells_of_the_palace_only_once() -> void:
	var progress := Progress.new()
	var screen := _win(ChapterCatalog.SUNKEN_LIBRARY, progress)
	assert_eq((screen.get_node("%Title") as Label).text, "RUN_WON")
	assert_string_contains((screen.get_node("%Opened") as Label).text, tr("CHAPTER_BROKEN_PALACE"))
	await _assert_fits(screen)
	screen = _win(ChapterCatalog.SUNKEN_LIBRARY, progress)
	assert_does_not_have(Array((screen.get_node("%Opened") as Label).text.split("     ")), tr("CHAPTER_OPENED") % tr("CHAPTER_BROKEN_PALACE"))


func _opened_names(screen: RunEndScreen) -> Array:
	return screen.get_node("%Unlocked").find_children("*", "Label", true, false).map(
		func(label: Label) -> String: return label.text)


func test_the_end_shows_the_reward_of_the_level_and_the_pistol() -> void:
	tracker._level_reward = &"pistol_powder"
	tracker._opened_pistol = true
	tracker._advance(GoalCatalog.KING_FLAWLESS, 1)
	run._did_win = true
	tracker.progress.earn_wax(65)
	tracker._earned_wax = 65
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	assert_eq(_opened_names(screen), ["PART_PISTOL_POWDER", "LOOK_DAWN", "SWORD_ANTIQUE_PISTOL"])
	await _assert_fits(screen)


func test_what_a_level_and_a_goal_open_together_is_shown_once() -> void:
	var screen := _win(ChapterCatalog.FADING_CATHEDRAL, Progress.new())
	assert_eq(_opened_names(screen).count("ITEM_ECHO"), 1)


func test_the_end_looks_forward_to_the_next_reward_of_the_chapter() -> void:
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	var plate: Control = screen.get_node("%NextReward")
	var texts := plate.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	assert_eq(texts, [tr("RUN_NEXT_REWARD") % 1, "ITEM_ECHO"])
	assert_eq((screen.get_node("%Goals") as Control).get_child_count(), 3, "after a defeat too")


func test_nothing_is_promised_once_everything_is_won() -> void:
	tracker = ProgressTracker.new(run, Progress.complete(), FakeProgressStore.new())
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	for node: String in ["%NextReward", "%GoalsTitle", "%Ahead"]:
		assert_false((screen.get_node(node) as Control).visible, node)


func test_the_end_shows_the_boons_too() -> void:
	run.inventory.add(ItemCatalog.find(ItemCatalog.ECHO))
	run.boons.add(BoonCatalog.find(&"dash_fire"))
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	assert_eq((screen.get_node("%Items") as Control).get_child_count(), 2)


func _finish_with_wax(earned: int, owned: int) -> RunEndScreen:
	tracker.progress.earn_wax(owned)
	tracker._earned_wax = earned
	var screen: RunEndScreen = _add("res://game/hud/run_end_screen.tscn")
	screen.show_result(run, tracker)
	return screen


func _wax_texts(screen: RunEndScreen) -> Array:
	return screen.get_node("%WaxNote").find_children("*", "Label", true, false).map(
		func(label: Label) -> String: return label.text)


func test_a_defeat_tells_how_much_wax_it_brought() -> void:
	var screen := _finish_with_wax(4, 4)
	assert_eq(_wax_texts(screen), [tr("WAX_GAINED") % 4, tr("WAX_MISSING") % 6])
	await _assert_fits(screen)


func test_the_end_leads_to_the_candle_that_can_be_lit_now() -> void:
	var screen := _finish_with_wax(6, 12)
	watch_signals(screen)
	assert_eq(_wax_texts(screen)[1], "WAX_READY")
	(screen.get_node("%Candles") as Button).pressed.emit()
	var candles: CandleScreen = screen.get_node("CandleScreen")
	assert_true(candles.visible)
	(candles._first_choice() as Button).pressed.emit()
	assert_signal_emit_count(screen, "candle_lit", 1)
	candles.close()
	assert_eq(_wax_texts(screen)[1], tr("WAX_MISSING") % 13, "he has 2 left, the next costs 15")


func test_without_wax_nobody_is_sent_to_the_candle_maker() -> void:
	var screen := _finish_with_wax(0, 0)
	for node: String in ["%WaxNote", "%Candles"]:
		assert_false((screen.get_node(node) as Control).visible, node)
