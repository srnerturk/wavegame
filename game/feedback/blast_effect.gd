class_name BlastEffect
extends MeshInstance3D
## An expanding ring of light: an explosion, or a beam touching a wall.

const SECONDS := 0.3
const BLAST_COLOR := Color(0.55, 1.0, 0.75)
## Reserved for explosions that hurt the player.
const DANGER_COLOR := Color(1.0, 0.35, 0.05)
const RING_THICKNESS := 0.12

var _radius: float
var _color: Color


static func create(radius: float, color: Color) -> BlastEffect:
	var effect := BlastEffect.new()
	effect._radius = radius
	effect._color = color
	return effect


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.albedo_color = _color
	var ring := TorusMesh.new()
	ring.outer_radius = 1.0
	ring.inner_radius = 1.0 - RING_THICKNESS
	mesh = ring
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scale = Vector3.ONE * 0.1
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector3.ONE * _radius, SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween.tween_property(material, "albedo_color:a", 0.0, SECONDS)
	tween.chain().tween_callback(queue_free)
