class_name PowerList
extends VBoxContainer
## What every item of this run does, for whoever has a moment to read.

## With more than this many, everything gets smaller.
const FEW := 10
const PICTURE_SIDE := 64.0
const SMALL_PICTURE_SIDE := 40.0
const SMALL_NAME_WIDTH := 130.0
const TITLE_SIZE := 34
const NAME_SIZE := 24
const SMALL_NAME_SIZE := 17
const EFFECT_SIZE := 20
const SMALL_EFFECT_SIZE := 15


## A learned spell changes what some items do.
func show_items(items: Array[Item], spell: Spell) -> void:
	for row in get_children():
		remove_child(row)
		row.queue_free()
	visible = not items.is_empty()
	add_child(_text("PAUSE_POWERS", TITLE_SIZE, &"CardName"))
	for item in items:
		add_child(_row(item, spell, items.size() > FEW))


func _row(item: Item, spell: Spell, is_small: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.add_child(ItemCard.create_picture(item.id, SMALL_PICTURE_SIDE if is_small else PICTURE_SIDE))
	var title := _text(ItemCard.name_key(item), SMALL_NAME_SIZE if is_small else NAME_SIZE, &"CardName")
	var effect := _text(ItemCard.effect_key(item, spell), SMALL_EFFECT_SIZE if is_small else EFFECT_SIZE, &"")
	var texts := BoxContainer.new()
	texts.vertical = not is_small
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 10 if is_small else -8)
	title.custom_minimum_size.x = SMALL_NAME_WIDTH if is_small else 0.0
	texts.add_child(title)
	texts.add_child(effect)
	row.add_child(texts)
	return row


func _text(key: String, size_of_letters: int, variation: StringName) -> Label:
	var label := Label.new()
	label.text = key
	label.theme_type_variation = variation
	label.add_theme_font_size_override("font_size", size_of_letters)
	return label
