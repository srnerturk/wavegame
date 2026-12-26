class_name BlastEffect
extends MeshInstance3D
## An expanding wave of light: an explosion, or a beam touching a wall.

const SECONDS := 0.3
const BLAST_COLOR := Color(0.55, 1.0, 0.75)
## Reserved for explosions that hurt the player.
const DANGER_COLOR := Color(1.0, 0.35, 0.05)
## What the player's own frost and fire look like.
const ELEMENT_COLORS: Dictionary[EnemyKind.Element, Color] = {
	EnemyKind.Element.NONE: BLAST_COLOR,
	EnemyKind.Element.ICE: SpecialEffect.ICE,
	EnemyKind.Element.FIRE: SpecialEffect.GOLD,
}
## How bright the wave is on average.
const BRIGHTNESS := 0.42
const SHADER := preload("res://game/feedback/shockwave.gdshader")

var _radius: float
var _color: Color


static func create(radius: float, color: Color) -> BlastEffect:
	var effect := BlastEffect.new()
	effect._radius = radius
	effect._color = color
	return effect


func _ready() -> void:
	var share := _share_of_light()
	if share == 0.0:
		queue_free()
		return
	var material := SpecialEffect.shader_material(SHADER, _color)
	material.set_shader_parameter("strength", share)
	var plane := GroundPlane.new()
	plane.cover(Vector2.ONE * 2.0, GroundPlane.GRAIN / _radius)
	mesh = plane
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scale = Vector3.ONE * 0.1
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector3.ONE * _radius, SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	SpecialEffect.tween_parameter(tween, material, &"fade", 0.0, 1.0, SECONDS)
	tween.chain().tween_callback(queue_free)


## An explosion that hurts the knight shines in full.
func _share_of_light() -> float:
	if _color == DANGER_COLOR:
		return 1.0
	return SharedLight.claim(self, SharedLight.of_circle(_radius, BRIGHTNESS), SECONDS * 0.7)
