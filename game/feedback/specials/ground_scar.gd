class_name GroundScar
extends MeshInstance3D
## The ground a special attack has struck, glowing in its cracks until it is cold.

const SHADER := preload("res://game/feedback/specials/ground_scar.gdshader")
const SECONDS := 2.0
## Under every warning, which must never be hidden.
const HEIGHT := 0.025


static func create(beam: Beam, color: Color) -> GroundScar:
	var scar := GroundScar.new()
	var line := beam as LineBeam
	var plane := GroundPlane.new()
	plane.cover(Vector2(line.reach, line.width) if line else Vector2.ONE * beam.reach * 2.0)
	if line:
		plane.center_offset = Vector3(line.reach / 2.0, 0.0, 0.0)
	var material := SpecialEffect.shader_material(SHADER, color)
	material.set_shader_parameter("size", plane.size)
	material.set_shader_parameter("is_lane", line != null)
	scar.mesh = plane
	scar.material_override = material
	scar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return scar


func _ready() -> void:
	var tween := create_tween().set_ignore_time_scale(true)
	SpecialEffect.tween_parameter(tween, material_override, &"cooled", 0.0, 1.0, SECONDS)
	tween.tween_callback(queue_free)
