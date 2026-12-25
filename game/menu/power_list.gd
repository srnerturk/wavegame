class_name PowerList
extends VBoxContainer
## What every power of this run does, for whoever has a moment to read.

## The more powers there are, the smaller each is written.
class Scale:
	extends RefCounted

	var picture_side: float
	var name_size: int
	var effect_size: int
	var gap: int
	## With a width, a name and its effect share one line. Without it the name stands above.
	var name_width: float

	func _init(p_picture_side: float, p_name_size: int, p_effect_size: int, p_gap: int, p_name_width := 0.0) -> void:
		picture_side = p_picture_side
		name_size = p_name_size
		effect_size = p_effect_size
		gap = p_gap
		name_width = p_name_width


const FEW := 10
const MANY := 18
const TITLE_SIZE := 34
const TEXTS_WIDTH := 520.0
const SEPARATION := 14

static var _large := Scale.new(64.0, 24, 19, 6)
static var _small := Scale.new(40.0, 19, 15, 6, 140.0)
static var _tiny := Scale.new(30.0, 18, 14, 4, 140.0)

var _scale: Scale


## A learned spell changes what some items do.
func show_items(items: Array[Item], spell: Spell) -> void:
	_begin("PAUSE_POWERS", items.size())
	for item in items:
		_add_row(item.id, ItemCard.name_key(item), ItemCard.effect_key(item, spell))


func show_boons(boons: Array[Boon]) -> void:
	_begin("PAUSE_GIFTS", boons.size())
	for boon in boons:
		_add_row(boon.id, Keepsake.name_key(boon.id), Keepsake.effect_key(boon.id))


func _begin(title: String, count: int) -> void:
	for row in get_children():
		remove_child(row)
		row.queue_free()
	visible = count > 0
	_scale = _large if count <= FEW else _small if count <= MANY else _tiny
	add_theme_constant_override("separation", _scale.gap)
	add_child(_text(title, TITLE_SIZE, &"CardName"))


func _add_row(id: StringName, name_key: String, effect_key: String) -> void:
	var is_on_one_line := _scale.name_width > 0.0
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", SEPARATION)
	var picture := ItemCard.create_picture(id, _scale.picture_side)
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(picture)
	var title := _text(name_key, _scale.name_size, &"CardName")
	title.custom_minimum_size.x = _scale.name_width
	var effect := _text(effect_key, _scale.effect_size, &"")
	effect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not is_on_one_line:
		effect.custom_minimum_size.x = TEXTS_WIDTH
		effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		effect.add_theme_constant_override("line_spacing", -3)
	var texts := BoxContainer.new()
	texts.vertical = not is_on_one_line
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 10 if is_on_one_line else -5)
	texts.add_child(title)
	texts.add_child(effect)
	row.add_child(texts)
	add_child(row)


func _text(key: String, size_of_letters: int, variation: StringName) -> Label:
	var label := Label.new()
	label.text = key
	label.theme_type_variation = variation
	label.add_theme_font_size_override("font_size", size_of_letters)
	return label
