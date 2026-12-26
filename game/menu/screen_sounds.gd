class_name ScreenSounds
extends Node
## Lets the choices of a menu be heard, for as long as the menu is in use. They sound on the screen board, because
## a choice often takes its own menu away.

var _focused: Control


func _ready() -> void:
	get_viewport().gui_focus_changed.connect(_on_focus_changed)


func _on_focus_changed(control: Control) -> void:
	var is_players_move := is_instance_valid(_focused) and _focused.is_visible_in_tree()
	_focused = control
	if not can_process():
		return
	if is_players_move:
		ScreenBoard.play(RunSounds.MOVE)
	if control is BaseButton and not control.pressed.is_connected(_confirm):
		control.pressed.connect(_confirm)


func _confirm() -> void:
	ScreenBoard.play(RunSounds.CONFIRM)
