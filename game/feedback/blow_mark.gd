class_name BlowMark
extends MeshInstance3D
## A warning with exactly the shape of the beam that is about to come.

const MATERIAL := preload("res://game/feedback/blow_mark.tres")

var progress := 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		set_instance_shader_parameter("progress", progress)


func _init() -> void:
	material_override = MATERIAL
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	hide()


func announce(blow: PlacedBeam) -> void:
	mesh = BeamMesh.build(blow.beam, blow.direction, 1.0)
	global_position = Ground.to_world(blow.origin, DangerMark.HEIGHT)
	var is_straight := blow.beam is LineBeam or blow.beam is TwinBeam
	set_instance_shader_parameter("size", BeamMesh.size_of(blow.beam))
	set_instance_shader_parameter("is_straight", is_straight)
	set_instance_shader_parameter("is_closed", not is_straight and not blow.beam is ArcBeam)
	progress = 0.0
	show()
