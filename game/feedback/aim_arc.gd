class_name AimArc
extends MeshInstance3D
## A faint arc of light on the ground that opens where the knight will strike.

const SHADER := preload("res://game/feedback/aim_arc.gdshader")
## Its picture reaches this far to every side.
const REACH := 1.5


static func create() -> AimArc:
	var arc := AimArc.new()
	var plane := GroundPlane.new()
	plane.cover(Vector2.ONE * REACH * 2.0)
	arc.mesh = plane
	var material := ShaderMaterial.new()
	material.shader = SHADER
	arc.material_override = material
	arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return arc


func point(aim: Vector2) -> void:
	rotation.y = -aim.angle()
