class_name CameraShake
extends Node
## Shakes its parent camera without disturbing the position it follows.

const SECONDS := 0.15

var _amplitude := 0.0
var _seconds_left := 0.0

@onready var _camera: Camera3D = get_parent()


func _process(delta: float) -> void:
	_seconds_left = maxf(0.0, _seconds_left - delta)
	var strength := _strength()
	_camera.h_offset = randf_range(-strength, strength)
	_camera.v_offset = randf_range(-strength, strength)


## A weaker shake is lost in a stronger one.
func shake(amplitude: float) -> void:
	var wanted := amplitude * Preferences.settings.shake_strength
	if wanted < _strength():
		return
	_amplitude = wanted
	_seconds_left = SECONDS


func _strength() -> float:
	return _amplitude * _seconds_left / SECONDS
