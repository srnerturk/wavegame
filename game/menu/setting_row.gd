class_name SettingRow
extends ForgedButton
## One thing to choose. Left and right step through its values, accepting goes round.

const ROW_SIZE := Vector2(980, 76)
const MARGIN := 64.0
const FONT_SIZE := 28
const VALUE_COLOR := Color(1.0, 0.82, 0.45)

var _name_key: String
## The highest value. The lowest is 0.
var _last: int
var _read: Callable
var _write: Callable
## From a value to its text key. Without one the value is shown in gems.
var _describe: Callable
var _gems: GemRow
var _text: Label


## An amount, shown in gems.
static func of_amount(name_key: String, last: int, read: Callable, write: Callable) -> SettingRow:
	return _create(name_key, last, read, write, Callable())


## One of a few named values.
static func of_choice(
	name_key: String, last: int, read: Callable, write: Callable, describe: Callable
) -> SettingRow:
	return _create(name_key, last, read, write, describe)


static func _create(
	name_key: String, last: int, read: Callable, write: Callable, describe: Callable
) -> SettingRow:
	var row := SettingRow.new()
	row._name_key = name_key
	row._last = last
	row._read = read
	row._write = write
	row._describe = describe
	return row


func _ready() -> void:
	custom_minimum_size = ROW_SIZE
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line.offset_left = MARGIN
	line.offset_right = -MARGIN
	add_child(line)
	var title := _label(_name_key)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(title)
	if _describe.is_valid():
		_text = _label("")
		_text.theme_type_variation = &"Number"
		_text.add_theme_color_override("font_color", VALUE_COLOR)
		line.add_child(_text)
	else:
		_gems = GemRow.create(_last)
		_gems.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(_gems)
	pressed.connect(_go_round)
	_refresh()


func _gui_input(event: InputEvent) -> void:
	if MenuScreen.is_step(event, "ui_left"):
		_step(-1)
	elif MenuScreen.is_step(event, "ui_right"):
		_step(1)
	elif _gems and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		grab_focus()
		_choose(_gems.amount_at(event.global_position.x - _gems.global_position.x))
		accept_event()


func _step(by: int) -> void:
	var wanted := clampi(_value() + by, 0, _last)
	if wanted != _value():
		_choose(wanted)
		ScreenBoard.play(RunSounds.MOVE)
	accept_event()


func _go_round() -> void:
	_choose((_value() + 1) % (_last + 1))


func _choose(value: int) -> void:
	_write.call(value)
	_refresh()


func _refresh() -> void:
	if _gems:
		_gems.amount = _value()
	else:
		_text.text = _describe.call(_value())


func _value() -> int:
	return int(_read.call())


func _label(text_key: String) -> Label:
	var label := Label.new()
	label.text = text_key
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	return label
