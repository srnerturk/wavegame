class_name SkipPrompt
extends CanvasLayer
## Offers to skip a scene and listens for it. Keys pressed meanwhile reach nothing else.

signal skipped

## Whoever is still hitting keys when the scene begins does not mean to skip it.
const GRACE_SECONDS := 0.8
const FADE_SECONDS := 0.6
const MODIFIERS: Array[Key] = [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]

var _seconds := 0.0

@onready var _hint: Label = $Hint


func _ready() -> void:
	_hint.modulate.a = 0.0
	create_tween().tween_property(_hint, "modulate:a", 1.0, FADE_SECONDS).set_delay(GRACE_SECONDS)


func _process(delta: float) -> void:
	_seconds += delta


func _input(event: InputEvent) -> void:
	if not _is_press(event):
		return
	get_viewport().set_input_as_handled()
	if _seconds >= GRACE_SECONDS:
		skipped.emit()


func _is_press(event: InputEvent) -> bool:
	if event is InputEventKey and (event as InputEventKey).keycode in MODIFIERS:
		return false
	var is_button := event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton
	return is_button and event.is_pressed() and not event.is_echo()
