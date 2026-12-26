extends GutTest
## Every word of every screen stays inside the picture, on small and large windows and in both languages.

const FULL_HD := Vector2(1920, 1080)
const WINDOWS: Array[Vector2i] = [
	Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160), Vector2i(1920, 1200)]
const LONG_NOTICES: Array[String] = [
	"CANDLE_BREATH_WORKED", "CURSED_ROOM", "GUARDS_BREAK_SHIELD", "SCRIBE_WRITES", "LIBRARIAN_HEARS",
	"EDGE_IS_BROKEN", "LIGHT_IS_PULLED", "LIGHT_SWALLOWED", "CANDLES_SHOW_IMAGES", "IMAGES_AWAKE", "PERFECT_DODGE"]

var run: RunSession

var _language := TranslationServer.get_locale()


func after_each() -> void:
	get_tree().paused = false
	TranslationServer.set_locale(_language)


## As the project sets it: the picture grows with the window, and shows more where the window is taller.
func _window(size: Vector2i) -> SubViewport:
	var share := minf(size.x / FULL_HD.x, size.y / FULL_HD.y)
	var window := SubViewport.new()
	window.size = size
	window.size_2d_override = Vector2i((Vector2(size) / share).round())
	window.size_2d_override_stretch = true
	add_child_autofree(window)
	return window


func _open(screen_name: String, window: SubViewport) -> Node:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new([3, 5, 8, 1]))
	var progress := Progress.complete()
	var path: String = {
		"main_menu": "menu", "chapter_screen": "menu", "settings_screen": "menu", "how_to_play_screen": "menu",
		"pause_screen": "menu", "achievements_screen": "menu", "candle_screen": "menu", "shop_screen": "shop",
		"reward_screen": "shop", "boon_screen": "shop", "sword_select_screen": "swords", "run_end_screen": "hud",
		"run_hud": "hud",
	}[screen_name]
	var screen: Node = load("res://game/%s/%s.tscn" % [path, screen_name]).instantiate()
	window.add_child(screen)
	match screen_name:
		"chapter_screen", "achievements_screen", "candle_screen":
			screen.open_for(progress)
		"settings_screen", "how_to_play_screen":
			screen.open()
		"pause_screen":
			screen.show_place(ChapterCatalog.all()[2], Difficulty.at(5))
			screen.show_powers(ItemCatalog.all().slice(0, 8), BoonCatalog.rare())
			screen.open()
		"shop_screen":
			screen.open(Shop.new(run.wallet, run.hearts, run.inventory, ScriptedRandom.new([2, 7]), 1.5), run.wallet, true)
		"reward_screen":
			screen.open(Reward.new(run.wallet, run.inventory, ScriptedRandom.new([4, 6])))
		"boon_screen":
			var owned := BoonSet.new()
			owned.add(BoonCatalog.find(&"finisher_ice"))
			var options: Array[Boon] = [
				BoonCatalog.find(&"special_ice"), BoonCatalog.find(&"special_spark"), BoonCatalog.find(&"crown_light")]
			screen.open(options, owned)
		"sword_select_screen":
			screen.open(Run.SWORDS, progress)
		"run_end_screen":
			_end(screen)
		"run_hud":
			_fight(screen)
	return screen


func _end(screen: RunEndScreen) -> void:
	var tracker := ProgressTracker.new(run, Progress.new(), FakeProgressStore.new())
	for item in ItemCatalog.all():
		run.inventory.add(item)
	tracker.progress.earn_wax(65)
	tracker._earned_wax = 65
	tracker._level_reward = &"pistol_powder"
	tracker._opened_pistol = true
	tracker._opened_level = 4
	screen.show_result(run, tracker)
	screen.parade.skip()


func _fight(hud: RunHud) -> void:
	run.skip_to_boss()
	run.add_enemy(1, EnemyCatalog.DAWNLESS_COMMANDER)
	for item in ItemCatalog.all():
		run.inventory.add(item)
	hud.show_run(run, Color.CYAN)
	hud.show_shots(6, 0, true)
	hud.announce_boss("ENEMY_DAWNLESS_COMMANDER")


func test_no_word_leaves_the_picture(
	screen_name: String = use_parameters([
		"main_menu", "chapter_screen", "settings_screen", "how_to_play_screen", "pause_screen", "achievements_screen",
		"candle_screen", "shop_screen", "reward_screen", "boon_screen", "sword_select_screen", "run_end_screen", "run_hud"])
) -> void:
	for size in WINDOWS:
		for language in Settings.LANGUAGES:
			TranslationServer.set_locale(language)
			var window := _window(size)
			var screen := _open(screen_name, window)
			await wait_process_frames(4)
			var pages: int = screen.PAGES.size() if screen is HowToPlayScreen else (
				screen.get_node("%Tabs").get_child_count() if screen is AchievementsScreen else 1)
			for page in pages:
				if pages > 1:
					screen.turn_to(page)
					await wait_process_frames(2)
				_assert_inside(screen, window, "%s, page %d, %s, %s" % [screen_name, page, size, language])
			get_tree().paused = false
			window.free()


func _assert_inside(screen: Node, window: SubViewport, where: String) -> void:
	var picture := Rect2(Vector2.ZERO, window.size_2d_override).grow(1.0)
	var strays: Array[String] = []
	for node in screen.find_children("*", "Control", true, false):
		var control := node as Control
		if not control.is_visible_in_tree() or not (control is Label or control is Button):
			continue
		if not picture.encloses(control.get_global_rect()):
			strays.append("%s %s" % [control.get("text"), control.get_global_rect()])
		var label := control as Label
		if label and label.get_visible_line_count() < label.get_line_count():
			strays.append("cut: %s" % label.text)
	assert_eq(strays, [] as Array[String], where)


func test_long_notices_fit_on_the_smallest_picture() -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		var hud: RunHud = load("res://game/hud/run_hud.tscn").instantiate()
		_window(WINDOWS[0]).add_child(hud)
		var notice: Label = hud.get_node("Notice")
		for key in LONG_NOTICES:
			hud.announce(key)
			var wide := notice.get_theme_font("font").get_string_size(
				tr(key), HORIZONTAL_ALIGNMENT_LEFT, -1, notice.get_theme_font_size("font_size")).x
			assert_lt(wide, FULL_HD.x - 60.0, "%s in %s" % [key, language])
