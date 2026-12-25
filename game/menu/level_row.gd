class_name LevelRow
extends HBoxContainer
## The levels of a chapter as gems, what the chosen one changes and what beating it brings.

## The player points at a level, open or not.
signal asked_for(level: int)

const RULE_WIDTH := 980.0
const TITLE_SIZE := 28
const RULE_SIZE := 24
const RULE_HEIGHT := 72.0

var level := 1
## Those above it are still locked.
var highest := 1

var _title := Label.new()
var _gems := GemRow.create(Difficulty.HIGHEST)
var _rule := Label.new()
var _reward := RewardPlate.new()


static func rule_key(p_level: int) -> String:
	return "LEVEL_%d_RULE" % p_level


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 22)
	var texts := VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 10)
	add_child(texts)
	add_child(_reward)
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 24)
	texts.add_child(line)
	_title.theme_type_variation = &"Number"
	_title.add_theme_font_size_override("font_size", TITLE_SIZE)
	line.add_child(_title)
	_gems.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_gems.mouse_filter = Control.MOUSE_FILTER_STOP
	_gems.gui_input.connect(_on_gems_input)
	line.add_child(_gems)
	_rule.custom_minimum_size = Vector2(RULE_WIDTH, RULE_HEIGHT)
	_rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rule.add_theme_font_size_override("font_size", RULE_SIZE)
	texts.add_child(_rule)


func show_level(p_level: int, p_highest: int) -> void:
	level = p_level
	highest = p_highest
	modulate.a = 1.0
	_title.text = tr("LEVEL_NUMBER") % level
	_gems.amount = level
	_gems.available = highest
	_rule.text = tr(rule_key(level))
	if level == highest and highest < Difficulty.HIGHEST:
		_rule.text += "\n" + tr("LEVEL_NEXT")


func show_reward(id: StringName, is_won: bool) -> void:
	_reward.show_reward(id, "LEVEL_REWARD", is_won)


## Keeps its place, so that the cards do not jump.
func show_nothing() -> void:
	modulate.a = 0.0


func _on_gems_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		asked_for.emit(_gems.amount_at(event.position.x))
