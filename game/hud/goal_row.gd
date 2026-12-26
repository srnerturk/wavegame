class_name GoalRow
extends HBoxContainer
## A goal still to be reached: what it opens, and how far it has come.

const PICTURE_SIDE := 36.0
const NAME_WIDTH := 620.0
const BAR_WIDTH := 240.0
const COUNT_WIDTH := 170.0
const FONT_SIZE := 22


static func create(goal: Goal, tally: int) -> GoalRow:
	var row := GoalRow.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	row.add_child(ItemCard.create_picture(goal.unlocks, PICTURE_SIDE))
	row.add_child(RailBar.create(BAR_WIDTH, ratio_of(goal, tally)))
	row.add_child(_text(count_of(goal, tally), COUNT_WIDTH))
	row.add_child(_text(key_of(goal), NAME_WIDTH))
	return row


static func key_of(goal: Goal) -> String:
	return "GOAL_" + String(goal.id).to_upper()


static func count_of(goal: Goal, tally: int) -> String:
	return "%s / %s" % [CountLabel.written(mini(tally, goal.target)), CountLabel.written(goal.target)]


static func ratio_of(goal: Goal, tally: int) -> float:
	return float(tally) / goal.target


static func _text(text: String, width: float) -> Label:
	var label := Label.new()
	label.text = text
	label.custom_minimum_size.x = width
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	return label
