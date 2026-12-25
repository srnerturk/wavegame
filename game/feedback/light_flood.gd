class_name LightFlood
extends MeshInstance3D
## The wave of light that runs through a room when the last enemy falls.

const SECONDS := 1.3
const COLOR := Color(1.0, 0.84, 0.5)
const SHADER := preload("res://game/feedback/light_flood.gdshader")

var _reach: float


## It reaches every corner of a room of this size, wherever it begins.
static func create(room_size: Vector2) -> LightFlood:
	var flood := LightFlood.new()
	flood._reach = room_size.length()
	return flood


func _ready() -> void:
	var plane := GroundPlane.new()
	plane.cover(Vector2.ONE * _reach * 2.0, GroundPlane.GRAIN * 2.0)
	mesh = plane
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := SpecialEffect.shader_material(SHADER, COLOR)
	material.set_shader_parameter("strength", Preferences.flash_share)
	material_override = material
	var tween := create_tween().set_parallel()
	SpecialEffect.tween_parameter(tween, material, &"front", 0.0, _reach, SECONDS).set_ease(Tween.EASE_OUT)
	SpecialEffect.tween_parameter(tween, material, &"fade", 0.0, 1.0, SECONDS * 0.6).set_delay(SECONDS * 0.4)
	tween.chain().tween_callback(queue_free)
