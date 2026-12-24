class_name LightningEffect
extends MeshInstance3D
## A jagged spark leaping between two points.

const SECONDS := 0.2
const JOINTS := 6
const JITTER := 0.35
const WIDTH := 0.09
const COLOR := Color(0.7, 0.95, 1.0)

var _span: Vector2


static func create(span: Vector2) -> LightningEffect:
	var effect := LightningEffect.new()
	effect._span = span
	return effect


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = COLOR
	mesh = _build_mesh()
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tween := create_tween()
	tween.tween_property(material, "albedo_color:a", 0.0, SECONDS)
	tween.tween_callback(queue_free)


func _build_mesh() -> ArrayMesh:
	var side := _span.orthogonal().normalized()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in JOINTS + 1:
		var is_end := i == 0 or i == JOINTS
		var jitter := 0.0 if is_end else randf_range(-JITTER, JITTER)
		var joint := _span * i / JOINTS + side * jitter
		surface.add_vertex(Ground.to_world(joint - side * WIDTH))
		surface.add_vertex(Ground.to_world(joint + side * WIDTH))
	return surface.commit()
