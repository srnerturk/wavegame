extends GutTest
## Every card shows what it offers, and all of it fits on the card.

const CARD_SCENE := preload("res://game/shop/item_card.tscn")
## The frame stands on this.
const SILL := 44.0
const SWORDS := ["safak", "mizrak_isigi", "gunes_cekici", "ikiz_hancer", "isik_kamcisi"]


var _language := TranslationServer.get_locale()


func after_each() -> void:
	TranslationServer.set_locale(_language)


func _add_card() -> ItemCard:
	var card: ItemCard = CARD_SCENE.instantiate()
	add_child_autofree(card)
	return card


func _picture(card: ItemCard) -> Texture2D:
	return (card.get_node("%Picture") as TextureRect).texture


func _assert_fits(card: ItemCard, what: String) -> void:
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		await wait_process_frames(2)
		var column: Control = card.get_node("Column")
		var bottom := 0.0
		for child: Control in column.get_children():
			if child.visible:
				bottom = maxf(bottom, column.position.y + child.position.y + child.size.y)
		assert_lte(bottom, card.size.y - SILL, "%s in %s" % [what, language])


func test_every_item_has_its_own_picture() -> void:
	var seen: Array[Texture2D] = []
	for item in ItemCatalog.all():
		var card := _add_card()
		card.show_reward(item)
		assert_not_null(_picture(card), item.id)
		assert_does_not_have(seen, _picture(card), item.id)
		seen.append(_picture(card))


func test_a_heart_and_points_have_pictures_too() -> void:
	var heart := _add_card()
	heart.show_heart(Shop.HEART_PRICE, true)
	assert_not_null(_picture(heart))
	var points := _add_card()
	points.show_reward(null)
	assert_not_null(_picture(points))
	assert_ne(_picture(heart), _picture(points))


func test_every_item_fits_on_its_card(item: Item = use_parameters(ItemCatalog.all())) -> void:
	var card := _add_card()
	card.show_reward(item)
	await _assert_fits(card, item.id)


func test_every_chapter_fits_on_its_card(is_open: bool = use_parameters([true, false])) -> void:
	for chapter in ChapterCatalog.all().slice(0 if is_open else 1):
		var card := _add_card()
		card.show_chapter(chapter, Story.SUN_PIECES, is_open)
		assert_not_null(_picture(card), chapter.id)
		await _assert_fits(card, chapter.id)


func test_a_sword_card_shows_the_real_sword(file: String = use_parameters(SWORDS)) -> void:
	var sword: SwordResource = load("res://content/swords/%s.tres" % file)
	var model: Node = autofree(sword.model.instantiate())
	var wanted: MeshInstance3D = model.find_children("*", "MeshInstance3D", true, false)[0]
	var card := _add_card()
	card.show_sword(sword)
	var shown := card.find_children("*", "MeshInstance3D", true, false).map(
		func(mesh: MeshInstance3D) -> Mesh: return mesh.mesh
	)
	assert_has(shown, wanted.mesh)
	await _assert_fits(card, file)


func _pairs() -> Array:
	var pairs := []
	for spell_id in Reactions.PARTNERS:
		for item_id in Reactions.PARTNERS[spell_id]:
			pairs.append([spell_id, item_id])
	return pairs


func test_an_item_tells_how_it_reacts_with_the_spell(pair: Array = use_parameters(_pairs())) -> void:
	var card := _add_card()
	card.show_reward(ItemCatalog.find(pair[1]), Spell.find(pair[0]))
	var text: String = card.get_node("%Effect").text
	assert_ne(text, ItemCard.name_key(ItemCatalog.find(pair[1])) + "_EFFECT")
	assert_ne(tr(text), text, "it is translated")
	await _assert_fits(card, text)


func test_an_item_that_does_not_react_reads_as_always() -> void:
	var card := _add_card()
	card.show_reward(ItemCatalog.find(ItemCatalog.ECHO), Spell.find(Spell.ICE_WAVE))
	assert_eq(card.get_node("%Effect").text, "ITEM_ECHO_EFFECT")


func test_a_chosen_card_turns_to_gold() -> void:
	var card := _add_card()
	card.show_heart(Shop.HEART_PRICE, true)
	var frame: TextureRect = card.get_node("Frame")
	assert_eq(frame.texture, ItemCard.FRAME)
	card.grab_focus()
	assert_eq(frame.texture, ItemCard.FRAME_LIT)
	card.release_focus()
	assert_eq(frame.texture, ItemCard.FRAME)


func test_every_glass_that_is_asked_for_exists() -> void:
	for hue: StringName in ItemCard.HUES.values():
		assert_true(ResourceLoader.exists(ItemCard.GLASS_PATH % hue), hue)


func test_only_prices_show_the_purse() -> void:
	var card := _add_card()
	card.show_heart(Shop.HEART_PRICE, true)
	assert_true((card.get_node("%Purse") as Control).visible)
	card.show_reward(ItemCatalog.find(ItemCatalog.ECHO))
	assert_false((card.get_node("%Purse") as Control).visible)
