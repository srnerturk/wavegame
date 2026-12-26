extends GutTest
## Wax buys lasting candles, with keys and with the mouse, and every purchase is seen and saved.

const SCREEN := Vector2(1920, 1080)

var screen: CandleScreen
var progress: Progress

var _language := TranslationServer.get_locale()


func before_each() -> void:
	progress = Progress.new()
	screen = _picture().get_node("CandleScreen")


func after_each() -> void:
	TranslationServer.set_locale(_language)


func _picture() -> SubViewport:
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	picture.add_child(load("res://game/menu/candle_screen.tscn").instantiate())
	return picture


func _focus() -> Control:
	return screen.get_viewport().gui_get_focus_owner()


func _press(action: StringName) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = is_pressed
		screen.get_viewport().push_input(event)
	await wait_process_frames(1)


func _stand(id: StringName) -> CandleStand:
	return screen.stands[screen.stands.find_custom(func(stand: CandleStand) -> bool: return stand.strength.id == id)]


func _words() -> String:
	return (screen.get_node("%Words") as Label).text


func test_every_candle_stands_on_a_shelf_and_all_is_told() -> void:
	screen.open_for(progress)
	assert_eq(screen.stands.size(), StrengthCatalog.all().size())
	assert_eq(_stand(StrengthCatalog.BLADE)._price.text, "15")
	assert_eq(_stand(StrengthCatalog.BLADE)._flames.get_child_count(), 4)
	assert_eq(_words(), "CANDLES_WAIT")


func test_what_the_next_step_gives_grows_with_the_steps() -> void:
	TranslationServer.set_locale("en")
	assert_string_contains(CandleStand.describe(StrengthCatalog.BLADE, 1), "5%")
	assert_string_contains(CandleStand.describe(StrengthCatalog.BLADE, 3), "15%")
	assert_string_contains(CandleStand.describe(StrengthCatalog.HEART, 2), "2")
	assert_string_contains(CandleStand.describe(StrengthCatalog.BREATH, 1), "2")
	assert_string_contains(CandleStand.describe(StrengthCatalog.PURSE, 2), "600")
	assert_string_contains(CandleStand.describe(StrengthCatalog.SUN, 1), "25%")
	assert_string_contains(CandleStand.describe(StrengthCatalog.WIND, 3), "21%")


func test_a_key_lights_what_the_wax_is_enough_for() -> void:
	progress.earn_wax(20)
	watch_signals(screen)
	screen.open_for(progress)
	assert_eq(_words(), "CANDLES_WELCOME")
	assert_eq(_focus(), _stand(StrengthCatalog.BLADE), "the first one that can be lit")
	await _press(&"ui_accept")
	assert_signal_emit_count(screen, "lit", 1)
	assert_eq(progress.strengths.step_of(StrengthCatalog.BLADE), 1)
	assert_eq((screen.get_node("%Wax") as Label).text, tr("WAX_TOTAL") % 5)
	assert_eq(_stand(StrengthCatalog.BLADE)._price.text, "25")
	assert_eq(_words(), "CANDLES_LIT")
	assert_eq(_stand(StrengthCatalog.BLADE).find_children("*", "CPUParticles2D", true, false).size(), 1)


func test_a_lasting_candle_has_a_sound_of_its_own() -> void:
	# The board outlives the tests and never plays the same sound twice in a moment.
	await wait_seconds(0.2)
	progress.earn_wax(20)
	watch_signals(ScreenBoard)
	screen.open_for(progress)
	await _press(&"ui_accept")
	assert_signal_emitted_with_parameters(ScreenBoard, "played", [RunSounds.LASTING_CANDLE])


func test_too_little_wax_lights_nothing() -> void:
	watch_signals(screen)
	screen.open_for(progress)
	await _press(&"ui_accept")
	assert_signal_not_emitted(screen, "lit")
	assert_eq(_words(), "CANDLES_TOO_DEAR")


func test_a_candle_that_burns_to_the_end_costs_nothing_more() -> void:
	screen.open_for(Progress.complete())
	assert_eq(_words(), "CANDLES_ALL_LIT")
	assert_eq(_stand(StrengthCatalog.HEART)._price.text, "CANDLE_FULL")
	await _press(&"ui_accept")
	assert_eq(_words(), "CANDLES_DONE")


func test_a_click_lights_a_candle() -> void:
	progress.earn_wax(20)
	screen.open_for(progress)
	await wait_process_frames(3)
	for is_pressed: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = is_pressed
		click.position = _stand(StrengthCatalog.PURSE).get_global_rect().get_center()
		screen.get_viewport().push_input(click)
	assert_eq(progress.strengths.step_of(StrengthCatalog.PURSE), 1)


func test_the_keys_reach_every_candle_and_the_way_back() -> void:
	screen.open_for(progress)
	assert_eq(_focus(), screen.stands[0])
	await _press(&"ui_right")
	await _press(&"ui_right")
	assert_eq(_focus(), screen.stands[2])
	await _press(&"ui_down")
	assert_eq(_focus(), screen.stands[5])
	await _press(&"ui_down")
	assert_eq(_focus(), screen.get_node("%Back"))
	await _press(&"ui_up")
	assert_eq(_focus(), screen.stands[5])
	await _press(&"ui_cancel")
	assert_false(screen.visible)


func test_it_fits_in_every_language_on_every_visit() -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		for visitor: Progress in [Progress.new(), Progress.complete()]:
			screen.open_for(visitor)
			await wait_process_frames(3)
			var needed := (screen.get_node("Center") as Control).get_combined_minimum_size()
			assert_lte(needed.x, SCREEN.x - 60.0, language)
			assert_lte(needed.y, SCREEN.y - 20.0, language)
			for stand in screen.stands:
				assert_lte(stand._plate.size.y, CandleStand.SIZE.y - CandleStand.PLATE_TOP, stand.name)
				assert_lte(stand._plate.size.x, CandleStand.SIZE.x)
				assert_lte(stand._effect.get_line_count(), 2, stand._effect.text)
			screen.close()


func test_the_fireside_stays_a_faint_glow_once_the_screen_is_there() -> void:
	screen.open_for(progress)
	await wait_seconds(Backdrop.SECONDS + 0.1)
	var fireside: CanvasItem = screen.get_node("Fireside")
	assert_lt(fireside.modulate.a * fireside.self_modulate.a, 0.3)


func test_every_word_is_known() -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		for strength in StrengthCatalog.all():
			assert_ne(tr(CandleStand.name_key(strength.id)), CandleStand.name_key(strength.id))
		for key: String in [
			"MENU_CANDLES", "CANDLE_FULL", "CANDLES_WELCOME", "CANDLES_WAIT", "CANDLES_LIT", "CANDLES_TOO_DEAR",
			"CANDLES_DONE", "CANDLES_ALL_LIT", "WAX_TOTAL", "WAX_GAINED", "WAX_READY", "WAX_MISSING", "WAX_ALL_LIT"]:
			assert_ne(tr(key), key)


func test_the_main_menu_leads_to_him_and_saves_at_once() -> void:
	var store := FakeProgressStore.new()
	store.progress = progress
	progress.earn_wax(40)
	var menu: MainMenu = load("res://game/menu/main_menu.tscn").instantiate()
	menu.progress_store = store
	add_child_autofree(menu)
	watch_signals(store)
	for visit in 2:
		menu.get_node("%Candles").pressed.emit()
		var candles: CandleScreen = menu.get_node("CandleScreen")
		assert_true(candles.visible)
		candles.stands[1].pressed.emit()
		assert_eq(store.saves, visit + 1)
		candles.close()
	await wait_process_frames(2)
	assert_lte((menu.get_node("Interface/Column") as Control).get_combined_minimum_size().y, SCREEN.y - 40.0)
