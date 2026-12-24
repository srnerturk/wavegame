class_name CometTailEffect
extends SpecialEffect
## The whip's special: a comet races around the player and draws its burning tail behind it.

const TAIL_DEGREES := 200.0
const TURNS := 1.75
const RACE_SECONDS := 0.65
const FADE_SECONDS := 0.3
const HEAD_RADIUS := 0.38
const HEIGHT := 0.8
const TAIL_STRENGTH := 1.5

var _sigil: ShaderMaterial


func _show_windup() -> void:
	_sigil = _add_sigil(GOLD)
	tween_parameter(_real_tween(), _sigil, &"grown", 0.0, 1.0, WINDUP_SECONDS).set_ease(Tween.EASE_OUT)


func _show_release() -> void:
	var orbit := Node3D.new()
	orbit.position.y = HEIGHT
	add_child(orbit)
	var tail := _add_mesh(BeamMesh.build(ArcBeam.new(_beam.reach, TAIL_DEGREES, 0), Vector2.RIGHT, 1.0), _tail_material())
	tail.reparent(orbit, false)
	var ball := SphereMesh.new()
	ball.radius = HEAD_RADIUS
	ball.height = HEAD_RADIUS * 2.0
	var head := _add_mesh(ball, light_material(GOLD))
	head.reparent(orbit, false)
	head.position = Ground.to_world(
		Vector2.from_angle(deg_to_rad(TAIL_DEGREES / 2.0)) * (_beam.reach - HEAD_RADIUS))
	var light := _add_light(GOLD, 2.4, 2.8)
	var tween := _real_tween()
	# The way the tail was built, so that the head stays in front.
	tween.tween_property(orbit, "rotation:y", -TAU * TURNS, RACE_SECONDS).set_ease(Tween.EASE_OUT).set_trans(
		Tween.TRANS_QUAD)
	tween_parameter(tween, tail.material_override, &"fade", 0.0, 1.0, FADE_SECONDS).set_delay(RACE_SECONDS)
	tween.tween_property(head, "scale", Vector3.ONE * 0.01, FADE_SECONDS).set_delay(RACE_SECONDS)
	tween_parameter(tween, _sigil, &"fade", 0.0, 1.0, SECONDS * 0.8)
	tween.tween_property(light, "light_energy", 0.0, SECONDS * 0.9)
	add_child(LightDust.create_around(_beam.reach, GOLD))
	_burst(CYAN)


func _tail_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = BeamEffect.SHADER
	material.set_shader_parameter("core_color", CYAN)
	material.set_shader_parameter("rim_color", GOLD)
	material.set_shader_parameter("strength", TAIL_STRENGTH)
	material.set_shader_parameter("size", BeamMesh.size_of(ArcBeam.new(_beam.reach, TAIL_DEGREES, 0)))
	return material


func _light_color() -> Color:
	return GOLD
