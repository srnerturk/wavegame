class_name SunfallEffect
extends SpecialEffect
## The hammer's special: a small sun falls from the sky and the floor cracks open under it.

const SUN_SHADER := preload("res://game/feedback/specials/sun.gdshader")
const CRACKS := preload("res://content/models/effects/cracks.glb")
const SUN_RADIUS := 1.0
const SKY_HEIGHT := 9.0
const BURST_SECONDS := 0.4
const CRACK_SECONDS := 0.12
const CHIPS := 18
const CHIP_COLOR := Color(0.32, 0.34, 0.42)

var _sigil: ShaderMaterial
var _sun: MeshInstance3D


func _show_windup() -> void:
	_sigil = _add_sigil(GOLD)
	var ball := SphereMesh.new()
	ball.radius = SUN_RADIUS
	ball.height = SUN_RADIUS * 2.0
	_sun = _add_mesh(ball, shader_material(SUN_SHADER, GOLD))
	_sun.position.y = SKY_HEIGHT
	var tween := _real_tween()
	tween_parameter(tween, _sigil, &"grown", 0.0, 1.0, WINDUP_SECONDS)
	tween.tween_property(_sun, "position:y", SUN_RADIUS, WINDUP_SECONDS).set_ease(Tween.EASE_IN).set_trans(
		Tween.TRANS_QUAD
	)


func _show_release() -> void:
	_sun.position.y = SUN_RADIUS * 0.5
	var glow := light_material(GOLD)
	var cracks: Node3D = CRACKS.instantiate()
	for mesh: MeshInstance3D in cracks.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = glow
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cracks.position.y = FLOOR_HEIGHT
	cracks.scale = Vector3.ONE * 0.1
	add_child(cracks)
	var light := _add_light(GOLD, 2.4, 3.0)
	var tween := _real_tween()
	tween.tween_property(cracks, "scale", Vector3.ONE * _beam.reach, CRACK_SECONDS)
	tween.tween_property(glow, "albedo_color:a", 0.0, SECONDS * 0.7).set_delay(SECONDS * 0.3)
	tween.tween_property(_sun, "scale", Vector3.ONE * _beam.reach / SUN_RADIUS, BURST_SECONDS).set_ease(
		Tween.EASE_OUT
	).set_trans(Tween.TRANS_QUART)
	tween_parameter(tween, _sun.material_override, &"fade", 0.0, 1.0, BURST_SECONDS)
	tween_parameter(tween, _sigil, &"fade", 0.0, 1.0, BURST_SECONDS)
	tween.tween_property(light, "light_energy", 0.0, SECONDS * 0.8)
	_burst(Color.WHITE)
	add_child(ShatterEffect.create(Vector2.ZERO, CHIP_COLOR, CHIPS))
	add_child(LightDust.create_around(_beam.reach, GOLD))

func _light_color() -> Color:
	return GOLD
