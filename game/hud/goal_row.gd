class_name GoalRow
extends HBoxContainer
## A goal still to be reached, and how far it has come.

const NAME_WIDTH := 640.0
const BAR_SIZE := Vector2(300, 14)
const COUNT_WIDTH := 240.0
const FONT_SIZE := 24


static func create(goal: Goal, tally: int) -> GoalRow:
	var row := GoalRow.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	row.add_child(_text(key_of(goal), NAME_WIDTH, HORIZONTAL_ALIGNMENT_RIGHT))
	var bar := ProgressBar.new()
	bar.custom_minimum_size = BAR_SIZE
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	bar.max_value = goal.target
	bar.value = tally
	row.add_child(bar)
	row.add_child(_text(count_of(goal, tally), COUNT_WIDTH, HORIZONTAL_ALIGNMENT_LEFT))
	return row


static func key_of(goal: Goal) -> String:
	return "GOAL_" + String(goal.id).to_upper()


static func count_of(goal: Goal, tally: int) -> String:
	return "%d / %d" % [tally, goal.target]


static func _text(text: String, width: float, side: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.text = text
	label.custom_minimum_size.x = width
	label.horizontal_alignment = side
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	return label
