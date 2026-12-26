class_name PairNote
extends PanelContainer
## Hangs below the card of a boon whose element the player already has, and tells what the two do together.

const SIZE := Vector2(340, 118)
const MEDAL_SIDE := 48.0
## Without it a label would first fold itself as narrow as it can, and stay tall.
const TEXT_WIDTH := 220.0
const TITLE_SIZE := 25
const TEXT_SIZE := 18
const EFFECT_KEYS: Dictionary[Boon.Element, String] = {
	Boon.Element.FIRE: "BOON_PAIR_FIRE",
	Boon.Element.ICE: "BOON_PAIR_ICE",
	Boon.Element.SPARK: "BOON_PAIR_SPARK",
}


## Keeps the place below a card that makes no pair.
static func nothing() -> Control:
	var gap := Control.new()
	gap.custom_minimum_size = SIZE
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap


static func create(owned: Boon, offered: Boon) -> PairNote:
	var note := PairNote.new()
	note.custom_minimum_size = SIZE
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.theme_type_variation = &"Plate"
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	note.add_child(row)
	var medal := Medal.of(owned.id, MEDAL_SIDE)
	medal.show_owned()
	row.add_child(medal)
	var texts := VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", -2)
	row.add_child(texts)
	texts.add_child(_text("BOON_PAIR", TITLE_SIZE, &"CardName"))
	var effect := _text(EFFECT_KEYS[offered.element], TEXT_SIZE, &"")
	effect.add_theme_color_override("font_color", Keepsake.light_of(offered.id))
	texts.add_child(effect)
	return note


static func _text(key: String, size_of_letters: int, variation: StringName) -> Label:
	var label := Label.new()
	label.text = key
	label.theme_type_variation = variation
	label.custom_minimum_size.x = TEXT_WIDTH
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing", -2)
	label.add_theme_font_size_override("font_size", size_of_letters)
	return label
