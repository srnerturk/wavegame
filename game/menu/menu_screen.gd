class_name MenuScreen
extends CanvasLayer
## A screen that lies over another one, keeps the focus to itself and gives it back when it closes.

signal closed

var _focused_before: Control


func _ready() -> void:
	hide()


func open() -> void:
	_focused_before = get_viewport().gui_get_focus_owner()
	show()
	_first_choice().grab_focus()


func close() -> void:
	if not visible:
		return
	hide()
	if is_instance_valid(_focused_before) and _focused_before.is_visible_in_tree():
		_focused_before.grab_focus()
	closed.emit()


## Screens inside this one hear of the event first, so only the topmost one steps back.
func _unhandled_input(event: InputEvent) -> void:
	if visible and _is_way_back(event):
		get_viewport().set_input_as_handled()
		_step_back()


func _is_way_back(event: InputEvent) -> bool:
	return event.is_action_pressed("ui_cancel")


func _step_back() -> void:
	close()


func _first_choice() -> Control:
	return null


## Up and down go round among these and lead nowhere else.
static func tie_together(choices: Array[Control]) -> void:
	for i in choices.size():
		var choice := choices[i]
		var above := choice.get_path_to(choices[i - 1])
		var below := choice.get_path_to(choices[(i + 1) % choices.size()])
		choice.focus_neighbor_top = above
		choice.focus_previous = above
		choice.focus_neighbor_bottom = below
		choice.focus_next = below
		choice.focus_neighbor_left = ^"."
		choice.focus_neighbor_right = ^"."
