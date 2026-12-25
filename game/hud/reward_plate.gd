class_name RewardPlate
extends PanelContainer
## A small tablet with something to win: its picture, its name and a line above it.

const SIZE := Vector2(430, 112)
const MEDAL_SIDE := 62.0
const TEXT_WIDTH := 290.0
const CAPTION_SIZE := 19
const NAME_SIZE := 32
const WON_COLOR := Color(1.0, 0.82, 0.45)

var _caption := _label(CAPTION_SIZE, &"")
var _name := _label(NAME_SIZE, &"CardName")
var _row := HBoxContainer.new()
var _medal: Medal


func _init() -> void:
	custom_minimum_size = SIZE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme_type_variation = &"Plate"
	_row.add_theme_constant_override("separation", 26)
	add_child(_row)
	var texts := VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", -4)
	texts.add_child(_caption)
	texts.add_child(_name)
	_row.add_child(texts)


## Once it is won, the line above says so.
func show_reward(id: StringName, caption: String, is_won: bool) -> void:
	if _medal:
		_row.remove_child(_medal)
		_medal.queue_free()
	_medal = Medal.of(id, MEDAL_SIDE)
	_row.add_child(_medal)
	_row.move_child(_medal, 0)
	if is_won:
		_medal.show_owned()
	else:
		_medal.show_next()
	_name.text = Keepsake.name_key(id)
	_caption.text = "REWARD_WON" if is_won else caption
	if is_won:
		_caption.add_theme_color_override("font_color", WON_COLOR)
	else:
		_caption.remove_theme_color_override("font_color")


func _label(size_of_letters: int, variation: StringName) -> Label:
	var label := Label.new()
	label.custom_minimum_size.x = TEXT_WIDTH
	label.theme_type_variation = variation
	label.add_theme_font_size_override("font_size", size_of_letters)
	return label
