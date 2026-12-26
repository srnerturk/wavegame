class_name Heat
extends Node3D
## Iron and stone that begin to glow before they hurt. What hangs below it lights up along with the model.

## So much at once, or the first moment of a warning would go unseen.
const FIRST_SHARE := 0.35
const COOLING_SECONDS := 0.3

@export var model: Node3D

var share := 0.0:
	set(value):
		if (share > 0.0) != (value > 0.0):
			BodyTint.warn(model, value > 0.0)
		share = value
		for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			mesh.set_instance_shader_parameter(&"menace", share)
		for ember: Node3D in get_children():
			ember.visible = share > 0.0
			ember.scale = Vector3.ONE * maxf(share, 0.01)

var _changing: Tween


func _ready() -> void:
	share = share


func rise(seconds: float) -> void:
	_change(FIRST_SHARE, 1.0, seconds)


func stay() -> void:
	_stop()
	share = 1.0


func cool() -> void:
	_change(share, 0.0, COOLING_SECONDS)


func _change(from: float, to: float, seconds: float) -> void:
	_stop()
	share = from
	_changing = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_changing.tween_property(self, "share", to, seconds)


func _stop() -> void:
	if _changing:
		_changing.kill()
