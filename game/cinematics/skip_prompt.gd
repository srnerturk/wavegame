class_name SkipPrompt
extends CanvasLayer
## Leads through a scene: a click, Space, Enter or A goes on, Esc or Start skips the rest. Keys pressed meanwhile reach nothing else.

signal advanced
signal skipped

## Whoever is still hitting keys when something new begins does not mean it.
const GRACE_SECONDS := 0.8
const FADE_SECONDS := 0.6

var _seconds := 0.0

@onready var _hint: Label = $Hint


func _ready() -> void:
	Pointer.device_changed.connect(_name_keys)
	_name_keys()
	_hint.modulate.a = 0.0
	create_tween().tween_property(_hint, "modulate:a", 1.0, FADE_SECONDS).set_delay(GRACE_SECONDS)


func _name_keys() -> void:
	_hint.text = "SKIP_SCENE_PAD" if Pointer.is_pad_used else "SKIP_SCENE"


## Something new begins that nobody should miss.
func wait_again() -> void:
	_seconds = 0.0


func _process(delta: float) -> void:
	_seconds += delta


func _input(event: InputEvent) -> void:
	if not _is_press(event):
		return
	get_viewport().set_input_as_handled()
	if _seconds < GRACE_SECONDS:
		return
	if event.is_action("pause"):
		skipped.emit()
	elif leads_on(event):
		advanced.emit()


## Only keys one presses on purpose. The one for the volume is none of them.
static func leads_on(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		return (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	return event.is_action("ui_accept")


func _is_press(event: InputEvent) -> bool:
	var is_button := event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton
	return is_button and event.is_pressed() and not event.is_echo()
