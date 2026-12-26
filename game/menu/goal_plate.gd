class_name GoalPlate
extends PanelContainer
## A goal on a tablet of its own: what it opens, what to do for it and how far that has come.

const HEIGHT := 120.0
const MEDAL_SIDE := 64.0
const BAR_WIDTH := 220.0
const NAME_SIZE := 27
const GOAL_SIZE := 20
const GOLD := Color(1.0, 0.82, 0.45)
const OPEN := Color(0.93, 0.89, 0.8)


static func create(goal: Goal, tally: int, width: float) -> GoalPlate:
	var is_reached := tally >= goal.target
	var plate := GoalPlate.new()
	plate.custom_minimum_size = Vector2(width, HEIGHT)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.theme_type_variation = &"Plate"
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 28)
	plate.add_child(row)
	var medal := Medal.of(goal.unlocks, MEDAL_SIDE)
	if is_reached:
		medal.show_owned()
	else:
		medal.show_next()
	row.add_child(medal)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", -4)
	row.add_child(texts)
	texts.add_child(_text(Keepsake.name_key(goal.unlocks), NAME_SIZE, &"CardName", GOLD))
	texts.add_child(_text(GoalRow.key_of(goal), GOAL_SIZE, &"", GOLD if is_reached else OPEN))
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 14)
	texts.add_child(line)
	line.add_child(RailBar.create(BAR_WIDTH, GoalRow.ratio_of(goal, tally)))
	line.add_child(_text(GoalRow.count_of(goal, tally), GOAL_SIZE, &"Number", GOLD if is_reached else OPEN))
	return plate


static func _text(text: String, size_of_letters: int, variation: StringName, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label.add_theme_font_size_override("font_size", size_of_letters)
	label.add_theme_color_override("font_color", color)
	return label
