class_name Ducker
extends Node
## Turns the other channels down for a while. It moves an amplifier of its own on each channel,
## so the volumes the player chose stay as they are.

const DEPTHS_DB: Dictionary[StringName, float] = {
	&"Music": -9.0, &"Ambience": -9.0, &"Action": -4.0
}
const DUCK_SECONDS := 0.1
const RESTORE_SECONDS := 0.35

var _depth := 0.0
var _tween: Tween


## The channels outlive the scene.
func _exit_tree() -> void:
	_set_depth(0.0)


func duck() -> void:
	_move_to(1.0, DUCK_SECONDS)


func restore() -> void:
	_move_to(0.0, RESTORE_SECONDS)


func _move_to(depth: float, seconds: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_ignore_time_scale(true)
	_tween.tween_method(_set_depth, _depth, depth, seconds)


func _set_depth(depth: float) -> void:
	_depth = depth
	for channel in DEPTHS_DB:
		var amplifier: AudioEffectAmplify = AudioServer.get_bus_effect(
			AudioServer.get_bus_index(channel), 0)
		amplifier.volume_db = DEPTHS_DB[channel] * depth
