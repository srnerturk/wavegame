class_name RewardStep
extends VBoxContainer
## One thing on the way: its medal, how to get it, its name and what it does.

enum State { WON, NEXT, LOCKED }

const WIDTH := 296.0
const MEDAL_SIDE := 122.0
## The points of its ring reach beyond the medal.
const MEDAL_HEIGHT := 178.0
const WAY_SIZE := 21
const NAME_SIZE := 33
const EFFECT_SIZE := 19
## Room for two lines, so that the last words stand side by side.
const EFFECT_HEIGHT := 52.0
const COLORS: Dictionary[State, Color] = {
	State.WON: Color(1.0, 0.82, 0.45),
	State.NEXT: Color(0.97, 0.94, 0.88),
	State.LOCKED: Color(0.62, 0.61, 0.68),
}
const WORDS: Dictionary[State, String] = {
	State.WON: "REWARD_WON", State.NEXT: "REWARD_NEXT", State.LOCKED: "LOCKED",
}


## The way tells what has to be done for it, already translated.
static func create(id: StringName, way: String, state: State, tells_effect := true) -> RewardStep:
	var step := RewardStep.new()
	step.custom_minimum_size.x = WIDTH
	step.mouse_filter = Control.MOUSE_FILTER_IGNORE
	step.add_theme_constant_override("separation", 0)
	var medal := Medal.of(id, MEDAL_SIDE)
	match state:
		State.WON:
			medal.show_owned()
		State.NEXT:
			medal.show_next()
		State.LOCKED:
			medal.show_locked()
	var place := CenterContainer.new()
	place.custom_minimum_size.y = MEDAL_HEIGHT
	place.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place.add_child(medal)
	step.add_child(place)
	step.add_child(_text(way, WAY_SIZE, &"Number", COLORS[state]))
	step.add_child(_text(Keepsake.name_key(id), NAME_SIZE, &"CardName", COLORS[state]))
	if tells_effect:
		step.add_child(_effect_of(id, state))
	step.add_child(_text(WORDS[state], WAY_SIZE, &"CardName", COLORS[state]))
	return step


static func _effect_of(id: StringName, state: State) -> Label:
	var effect := _text(Keepsake.effect_key(id), EFFECT_SIZE, &"", COLORS[State.LOCKED if state == State.LOCKED else State.NEXT])
	effect.custom_minimum_size.y = EFFECT_HEIGHT
	return effect


static func _text(text: String, size_of_letters: int, variation: StringName, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.custom_minimum_size.x = WIDTH
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing", -2)
	label.add_theme_font_size_override("font_size", size_of_letters)
	label.add_theme_color_override("font_color", color)
	return label
