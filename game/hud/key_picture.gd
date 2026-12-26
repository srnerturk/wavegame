class_name KeyPicture
extends CenterContainer
## The keys of some actions as the player finds them under their fingers. They come from the input
## map, and each of them lights up while it is held.

const HELD := Color(1.7, 1.45, 1.05)
const LEFT_STICK := preload("res://content/interface/key_stick.png")
const ROUND := preload("res://content/interface/key_round.png")
const SHOULDER := preload("res://content/interface/key_shoulder.png")
const MOUSE: Dictionary[MouseButton, Texture2D] = {
	MOUSE_BUTTON_LEFT: preload("res://content/interface/key_mouse_left.png"),
	MOUSE_BUTTON_RIGHT: preload("res://content/interface/key_mouse_right.png"),
}
const MOUSE_NAMES: Dictionary[MouseButton, String] = {
	MOUSE_BUTTON_LEFT: "mouse_left", MOUSE_BUTTON_RIGHT: "mouse_right"}
const FACE_BUTTONS: Dictionary[JoyButton, String] = {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y"}
const SHOULDERS: Dictionary[JoyButton, String] = {
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB"}
const STICK_AXES: Array[JoyAxis] = [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]
## The pictures are twice as sharp as they are shown.
const SHARPNESS := 2.0
const CAP_HEIGHT := 92.0
## Under a seal there is only room for a small one.
const SMALL_HEIGHT := 34.0
const SMALL_MOUSE := preload("res://content/interface/mouse_right.png")
## Four keys stand as on a keyboard, one above three, and are a little smaller.
const SMALL_CAP := 66.0
const OVERLAP := -6
const LETTER_SIZE := 38
const LETTER_COLOR := Color(1.0, 0.86, 0.56)
## The face of a pad button lies a little above the middle of its picture.
const FACE_SHIFT := 3.5

var is_small := false

## What is shown, for whoever cannot see it.
var names: Array[String] = []
var keys: Array[Control] = []

## The actions that light up each key.
var _actions: Array[Array] = []


func show_keys(actions: Array[StringName], is_pad: bool) -> void:
	for old in get_children():
		remove_child(old)
		old.queue_free()
	names.clear()
	keys.clear()
	_actions.clear()
	for action in actions:
		_add_key(action, _event_of(action, is_pad))
	add_child(_arranged())


func _process(_delta: float) -> void:
	for i in keys.size():
		keys[i].modulate = HELD if _actions[i].any(Input.is_action_pressed) else Color.WHITE


func _event_of(action: StringName, is_pad: bool) -> InputEvent:
	for event in InputMap.action_get_events(action):
		if (event is InputEventJoypadButton or event is InputEventJoypadMotion) == is_pad:
			return event
	return null


## A stick does the work of four keys, and is shown once.
func _add_key(action: StringName, event: InputEvent) -> void:
	if event == null:
		return
	var key_name := _name_of(event)
	var known := names.find(key_name)
	if known >= 0:
		_actions[known].append(action)
		return
	names.append(key_name)
	keys.append(_create_key(event, key_name))
	_actions.append([action])


func _name_of(event: InputEvent) -> String:
	if event is InputEventKey:
		return _letter_of(event)
	if event is InputEventMouseButton:
		return MOUSE_NAMES.get((event as InputEventMouseButton).button_index, event.as_text())
	if event is InputEventJoypadMotion and (event as InputEventJoypadMotion).axis in STICK_AXES:
		return "left_stick"
	if event is InputEventJoypadButton:
		var button := (event as InputEventJoypadButton).button_index
		return FACE_BUTTONS.get(button, SHOULDERS.get(button, event.as_text()))
	return event.as_text()


## Keys are bound to places. What is written there depends on the keyboard.
func _letter_of(event: InputEventKey) -> String:
	if event.physical_keycode == KEY_SPACE:
		return "KEY_SPACE"
	# Without a window there is no keyboard to ask.
	if DisplayServer.get_name() == "headless":
		return OS.get_keycode_string(event.physical_keycode)
	return OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(event.physical_keycode))


func _create_key(event: InputEvent, key_name: String) -> Control:
	if event is InputEventMouseButton and MOUSE.has((event as InputEventMouseButton).button_index):
		return _picture(MOUSE[(event as InputEventMouseButton).button_index])
	if key_name == "left_stick":
		return _picture(LEFT_STICK)
	if event is InputEventJoypadButton:
		var button := (event as InputEventJoypadButton).button_index
		if FACE_BUTTONS.has(button):
			return _lettered(ROUND, key_name)
		if SHOULDERS.has(button):
			return _lettered(SHOULDER, key_name)
	return _cap(key_name)


func _cap(letter: String) -> Label:
	var cap := Label.new()
	cap.text = letter
	if is_small:
		cap.theme_type_variation = &"Key"
		return cap
	cap.theme_type_variation = &"KeyCap"
	cap.custom_minimum_size = Vector2.ONE * CAP_HEIGHT
	cap.add_theme_color_override("font_color", LETTER_COLOR)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return cap


func _picture(texture: Texture2D) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.custom_minimum_size = texture.get_size() / SHARPNESS * _share_of(texture)
	picture.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return picture


func _lettered(texture: Texture2D, letter: String) -> TextureRect:
	var picture := _picture(texture)
	var label := Label.new()
	label.theme_type_variation = &"Number"
	label.text = letter
	var share := _share_of(texture)
	label.add_theme_font_size_override("font_size", roundi(LETTER_SIZE * share))
	label.add_theme_color_override("font_color", LETTER_COLOR)
	label.add_theme_constant_override("outline_size", 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	picture.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.offset_top = -FACE_SHIFT * share
	label.offset_bottom = -FACE_SHIFT * share
	return picture


## Small ones are all equally high.
func _share_of(texture: Texture2D) -> float:
	return SMALL_HEIGHT * SHARPNESS / texture.get_height() if is_small else 1.0


func _arranged() -> Control:
	if keys.size() < 4:
		return _row(keys)
	for cap in keys:
		cap.custom_minimum_size = Vector2.ONE * SMALL_CAP
		cap.theme_type_variation = &"KeyCapSmall"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", OVERLAP)
	rows.add_child(_row(keys.slice(0, 1)))
	rows.add_child(_row(keys.slice(1)))
	return rows


func _row(some: Array[Control]) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", OVERLAP)
	for key in some:
		row.add_child(key)
	return row
