class_name IceSheet
extends MeshInstance3D
## A frozen puddle. Whoever walks on it keeps gliding.

## Above the snow, below every warning.
const HEIGHT := 0.02
const SHADER := preload("res://game/rooms/ice_sheet.gdshader")

## The oval fills this frame.
@export var size := Vector2(8.0, 6.0)


func _ready() -> void:
	position.y = HEIGHT
	var plane := PlaneMesh.new()
	plane.size = size
	mesh = plane
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.render_priority = -1
	material_override = material


func to_area() -> Rect2:
	return Rect2(Ground.to_plane(global_position) - size / 2.0, size)
