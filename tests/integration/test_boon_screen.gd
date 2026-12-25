extends GutTest
## The candle maker's gifts tell their move, their element and what two of them do together.

const SCREEN := Vector2(1920, 1080)

var screen: BoonScreen

var _language := TranslationServer.get_locale()


func before_each() -> void:
	var picture := SubViewport.new()
	picture.size = SCREEN
	add_child_autofree(picture)
	screen = load("res://game/shop/boon_screen.tscn").instantiate()
	picture.add_child(screen)


func after_each() -> void:
	TranslationServer.set_locale(_language)


func _boons(ids: Array) -> Array[Boon]:
	var boons: Array[Boon] = []
	boons.assign(ids.map(func(id: StringName) -> Boon: return BoonCatalog.find(id)))
	return boons


func _owned(ids: Array = []) -> BoonSet:
	var owned := BoonSet.new()
	for boon in _boons(ids):
		owned.add(boon)
	return owned


func _card(index: int) -> ItemCard:
	return screen.get_node("%Cards").get_child(index)


func _pair(index: int) -> Control:
	return screen.get_node("%Pairs").get_child(index)


func _text(card: ItemCard, part: String) -> String:
	return (card.get_node("%" + part) as Label).text


func test_a_card_tells_the_move_and_the_effect() -> void:
	screen.open(_boons([&"dash_ice", &"throw_fire", &"special_spark"]), _owned())
	assert_eq(_text(_card(0), "Name"), "BOON_DASH_ICE")
	assert_eq(_text(_card(0), "Effect"), "BOON_DASH_ICE_EFFECT")
	assert_eq(_text(_card(0), "Price"), "BOON_MOVE_DASH")
	assert_eq(screen.get_viewport().gui_get_focus_owner(), _card(0))
	assert_false(screen.get_node("%Pairs").visible, "no pair, no gap")


func test_every_element_has_a_glass_of_its_own() -> void:
	screen.open(_boons([&"dash_ice", &"throw_fire", &"special_spark"]), _owned())
	var glasses := range(3).map(func(i: int) -> String: return (_card(i).get_node("Glass") as TextureRect).texture.resource_path)
	assert_string_ends_with(glasses[0], "glass_ice.png")
	assert_string_ends_with(glasses[1], "glass_gold.png")
	assert_string_ends_with(glasses[2], "glass_violet.png")


func test_the_same_element_makes_a_pair() -> void:
	screen.open(_boons([&"dash_ice", &"throw_fire", &"still_snow"]), _owned([&"finisher_ice"]))
	assert_true(_pair(0) is PairNote)
	var texts := _pair(0).find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	assert_eq(texts, ["BOON_PAIR", "BOON_PAIR_ICE"])
	assert_false(_pair(1) is PairNote)
	assert_false(_pair(2) is PairNote, "a rare one makes no pair")


func test_only_rare_ones_are_crowned_with_rays() -> void:
	screen.open(_boons([&"dash_ice", &"ember_heart"]), _owned())
	assert_false(_card(0).has_node("Rays"))
	assert_true(_card(1).has_node("Rays"))
	assert_eq(_text(_card(1), "Price"), "BOON_RARE")


func test_a_choice_is_told_once_and_closes_the_screen() -> void:
	watch_signals(screen)
	screen.open(_boons([&"dash_ice", &"throw_fire"]), _owned())
	_card(1).pressed.emit()
	assert_signal_emitted_with_parameters(screen, "chosen", [1])
	assert_false(screen.visible)


func test_it_fits_and_stays_in_the_middle_on_every_visit() -> void:
	var visits := [
		[&"finisher_spark", &"dash_spark", &"throw_spark"], [&"special_ice", &"shadow_step", &"dash_fire"],
		[&"crown_light", &"special_spark", &"still_snow"], [&"ember_heart"],
	]
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		for options: Array in visits:
			screen.open(_boons(options), _owned([&"special_spark", &"finisher_ice"]))
			await wait_process_frames(3)
			var column: Control = screen.get_node("Center/Column")
			assert_lte(column.size.y, SCREEN.y - 20.0, "%s %s" % [language, options])
			assert_almost_eq(column.get_global_rect().get_center().x, SCREEN.x / 2.0, 2.0)
			assert_eq(screen.get_node("%Cards").get_child_count(), options.size())
			for i in options.size() if screen.get_node("%Pairs").visible else 0:
				assert_almost_eq(_pair(i).global_position.x, _card(i).global_position.x, 1.0, "below its card")
				assert_almost_eq(_pair(i).size.y, PairNote.SIZE.y, 1.0)
			_card(0).pressed.emit()


func test_every_boon_fits_on_its_card() -> void:
	for boon in BoonCatalog.all():
		screen.open([boon], _owned())
		for language in Settings.LANGUAGES:
			TranslationServer.set_locale(language)
			await wait_process_frames(2)
			var column: Control = _card(0).get_node("Column")
			assert_lte(column.get_combined_minimum_size().y, 238.0, "%s in %s" % [boon.id, language])


func test_every_word_is_known() -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		var keys: Array = PairNote.EFFECT_KEYS.values() + ItemCard.MOVE_KEYS.values() + ["BOON_PAIR", "BOON_TITLE"]
		for boon in BoonCatalog.all():
			keys.append_array([Keepsake.name_key(boon.id), Keepsake.effect_key(boon.id)])
		for key: String in keys:
			assert_ne(tr(key), key)
