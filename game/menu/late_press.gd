class_name LatePress
extends Node
## Belongs into a screen that opens by itself. Dash, blow and "choose" share their buttons, so whoever still
## fights when the screen appears would choose something without having read it.

const GRACE_SECONDS := 0.5

@onready var _screen: CanvasLayer = get_parent()
## In real time: the last blow of a run is seen in slow motion.
@onready var _opened_at := Time.get_ticks_msec()


func _ready() -> void:
	_screen.visibility_changed.connect(func() -> void: _opened_at = Time.get_ticks_msec())


## Before any button hears of it.
func _input(event: InputEvent) -> void:
	if _screen.visible and is_press(event) and Time.get_ticks_msec() - _opened_at < GRACE_SECONDS * 1000.0:
		get_viewport().set_input_as_handled()


static func is_press(event: InputEvent) -> bool:
	var is_button := event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton
	return is_button and event.is_pressed()
