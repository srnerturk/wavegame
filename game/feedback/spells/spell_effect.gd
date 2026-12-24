@abstract
class_name SpellEffect
extends Node3D
## What a spell looks like when it leaves the hand. It covers exactly what the rules cover.

const SECONDS := 1.5
const SPREAD_SECONDS := 0.28
const ICE := Color(0.3, 0.72, 1.0)
const FLOOR_HEIGHT := 0.05
const LIGHT_ENERGY := 3.5

var _area: Beam


static func create(cast: SpellCast) -> SpellEffect:
	var effect: SpellEffect
	match cast.spell.id:
		Spell.ICE_WAVE:
			effect = IceWaveEffect.new()
		Spell.FLAME_WAVE:
			effect = FlameWaveEffect.new()
	effect._area = cast.area.beam
	effect.rotation.y = -cast.area.direction.angle()
	return effect


func _ready() -> void:
	_show()
	create_tween().tween_callback(queue_free).set_delay(SECONDS)


@abstract func _show() -> void


## Something that runs over the floor to the edge of the spell, then fades.
func _cover_floor(shader: Shader, color: Color) -> ShaderMaterial:
	var plane := GroundPlane.new()
	plane.cover(Vector2.ONE * _area.reach * 2.0)
	var ground := MeshInstance3D.new()
	ground.mesh = plane
	ground.material_override = SpecialEffect.shader_material(shader, color)
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.position.y = FLOOR_HEIGHT
	add_child(ground)
	var material: ShaderMaterial = ground.material_override
	material.set_shader_parameter("reach", _area.reach)
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, material, &"grown", 0.0, 1.0, SPREAD_SECONDS).set_ease(Tween.EASE_OUT)
	SpecialEffect.tween_parameter(tween, material, &"fade", 0.0, 1.0, SECONDS - SPREAD_SECONDS)
	return material


func _flash(color: Color, place: Vector2) -> void:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = LIGHT_ENERGY * Preferences.flash_share
	light.omni_range = _area.reach * 1.5
	light.position = Ground.to_world(place, 2.0)
	add_child(light)
	create_tween().tween_property(light, "light_energy", 0.0, SECONDS * 0.6)
