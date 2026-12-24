class_name ForgedButton
extends Button
## A plaque that catches the light when it is chosen.

const FLARE := Color(1.7, 1.55, 1.3)
const FLARE_SECONDS := 0.3

var _flare: Tween


func _init() -> void:
	focus_entered.connect(_catch_light)


func _catch_light() -> void:
	if not is_inside_tree():
		return
	if _flare:
		_flare.kill()
	self_modulate = FLARE
	_flare = create_tween().set_ignore_time_scale(true)
	_flare.tween_property(self, "self_modulate", Color.WHITE, FLARE_SECONDS)
