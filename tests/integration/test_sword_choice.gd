extends GutTest
## Six weapons stand side by side, and the knight's armour is chosen below them.

const SCREEN := Vector2(1920, 1080)

var screen: SwordSelectScreen

var _language := TranslationServer.get_locale()


func before_each() -> void:
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	screen = load("res://game/swords/sword_select_screen.tscn").instantiate()
	picture.add_child(screen)


func after_each() -> void:
	TranslationServer.set_locale(_language)


## The pistol is among them even before the run knows it.
func _weapons() -> Array[SwordResource]:
	var weapons: Array[SwordResource] = []
	for sword in Run.SWORDS:
		if sword.id != LevelRewards.PISTOL:
			weapons.append(sword)
	var pistol: SwordResource = Run.SWORDS[0].duplicate()
	pistol.id = LevelRewards.PISTOL
	weapons.append(pistol)
	return weapons


func _looks() -> LookRow:
	return screen.get_node("%Looks")


func _card(index: int) -> ItemCard:
	return screen.get_node("%Cards").get_child(index)


func _progress(levels: int) -> Progress:
	var progress := Progress.new()
	for chapter in ChapterCatalog.all():
		progress.beat_level(chapter, levels)
	return progress


func test_a_pistol_in_parts_tells_how_many_are_found() -> void:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.first(), 3)
	screen.open(_weapons(), progress)
	assert_true(_card(5).disabled)
	assert_eq((_card(5).get_node("%Effect") as Label).text, "SWORD_ANTIQUE_PISTOL_WAY")
	assert_eq((_card(5).get_node("%Price") as Label).text, "1 / 4")
	screen.open(_weapons(), _progress(3))
	assert_false(_card(5).disabled)


func test_there_is_no_choice_of_armour_with_only_one() -> void:
	screen.open(_weapons(), Progress.new())
	assert_false(_looks().visible)


func test_an_armour_is_chosen_and_told() -> void:
	watch_signals(screen)
	var progress := _progress(5)
	progress.wear(&"look_frost")
	screen.open(_weapons(), progress)
	assert_true(_looks().visible)
	assert_eq(_looks().choices.size(), progress.open_looks().size())
	assert_eq(_looks().worn_choice, _looks().choices[2])
	_looks().choices[0].pressed.emit()
	assert_signal_emitted_with_parameters(screen, "look_chosen", [&""])
	assert_eq(_looks().worn_choice, _looks().choices[0])
	assert_true(screen.visible, "the sword is still to be chosen")


func test_the_keys_lead_from_the_swords_to_the_armour_and_back() -> void:
	screen.open(_weapons(), _progress(5))
	var focus := screen.get_viewport().gui_get_focus_owner()
	assert_eq(focus, _card(0))
	var below: Control = focus.get_node(focus.focus_neighbor_bottom)
	assert_eq(below, _looks().worn_choice)
	assert_eq(below.get_node(below.focus_neighbor_top), focus)


func test_everything_fits_on_every_visit() -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		for progress: Progress in [Progress.new(), Progress.complete(), Progress.complete()]:
			screen.open(_weapons(), progress)
			await wait_process_frames(3)
			assert_eq(screen.get_node("%Cards").get_child_count(), 6)
			var seen := _card(0).get_global_rect().merge(_card(5).get_global_rect())
			assert_true(Rect2(Vector2.ZERO, SCREEN).grow(-30.0).encloses(seen), "%s %s" % [language, seen])
			assert_almost_eq(seen.get_center().x, SCREEN.x / 2.0, 2.0)
			var column: Control = screen.get_node("Center/Column")
			assert_lte(column.size.y, SCREEN.y - 20.0, language)
			assert_almost_eq(seen.size.y, (screen.get_node("Center/Column/Shelf") as Control).size.y, 2.0)
