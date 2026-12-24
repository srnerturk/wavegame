class_name TrailEffect
extends MeshInstance3D
## A strip of light left on the floor by one step of a dash.

const SECONDS := 0.45
const WIDTH := 1.0
const COLOR := Color(0.35, 0.9, 1.0, 0.7)
const BURNING_COLOR := Color(SpecialEffect.GOLD, 0.85)

var _step: Vector2
var _color: Color


static func create(step: Vector2, is_burning: bool = false) -> TrailEffect:
	var effect := TrailEffect.new()
	effect._step = step
	effect._color = BURNING_COLOR if is_burning else COLOR
	return effect


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.albedo_color = _color
	var plane := PlaneMesh.new()
	plane.size = Vector2(_step.length(), WIDTH)
	mesh = plane
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rotation.y = -_step.angle()
	var tween := create_tween()
	tween.tween_property(material, "albedo_color:a", 0.0, SECONDS)
	tween.tween_callback(queue_free)
