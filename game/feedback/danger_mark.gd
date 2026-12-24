class_name DangerMark
extends MeshInstance3D
## Embers under the floor: the ground they glow on is about to hurt.
## The whole area shows at once, and the glow reaches its edge when the blow lands.

enum Shape { CIRCLE, SQUARE, LANE }

const MATERIAL := preload("res://game/feedback/danger_mark.tres")

## A lane fills along its x axis, the others from the middle outwards.
@export var shape := Shape.CIRCLE:
	set(value):
		shape = value
		set_instance_shader_parameter("shape", shape)
@export var size := Vector2.ONE * 2.0:
	set(value):
		size = value
		_plane.size = size
		set_instance_shader_parameter("size", size)

var progress := 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		set_instance_shader_parameter("progress", progress)

var _plane := PlaneMesh.new()
var _filling: Tween


func _init() -> void:
	mesh = _plane
	material_override = MATERIAL
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	size = size
	shape = shape
	progress = progress


func cover_circle(radius: float) -> void:
	shape = Shape.CIRCLE
	size = Vector2.ONE * radius * 2.0


## Fills up on its own over the given time.
func fill(seconds: float) -> void:
	_stop_filling()
	progress = 0.0
	_filling = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_filling.tween_property(self, "progress", 1.0, seconds)


func fill_up() -> void:
	_stop_filling()
	progress = 1.0


func _stop_filling() -> void:
	if _filling:
		_filling.kill()
