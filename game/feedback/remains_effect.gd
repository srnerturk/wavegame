class_name RemainsEffect
extends Node3D
## What a slain enemy leaves for a moment: its body, thrown back and dissolving into light.
## The rules have already forgotten the enemy, so nothing can touch this.

const SHADER := preload("res://game/feedback/dissolve.gdshader")
const SECONDS := 0.35
const THROW := Vector3(0.9, 0.35, 0.9)
const TILT := 0.5

var _body: Node3D
var _away: Vector2
var _color: Color


## Takes over a body that is no longer in the scene.
static func create(body: Node3D, away: Vector2, color: Color) -> RemainsEffect:
	var effect := RemainsEffect.new()
	effect._body = body
	effect._away = away
	effect._color = color
	return effect


func _ready() -> void:
	_body.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_body)
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("light_color", _color)
	for mesh: MeshInstance3D in _body.find_children("*", "MeshInstance3D", true, false):
		mesh.material_overlay = null
		mesh.material_override = material
	var away := Ground.to_world(_away)
	var goal := position + Vector3(away.x * THROW.x, THROW.y, away.z * THROW.z)
	var tween := create_tween().set_parallel()
	tween.tween_method(
		func(gone: float) -> void: material.set_shader_parameter("gone", gone), 0.0, 1.0, SECONDS
	)
	tween.tween_property(self, "position", goal, SECONDS).set_ease(Tween.EASE_OUT).set_trans(
		Tween.TRANS_CUBIC
	)
	if not away.is_zero_approx():
		var tilted := Quaternion(Vector3.UP.cross(away).normalized(), TILT)
		tween.tween_property(self, "quaternion", tilted, SECONDS)
	tween.chain().tween_callback(queue_free)
