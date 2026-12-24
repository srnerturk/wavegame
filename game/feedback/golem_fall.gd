class_name GolemFall
extends Node3D
## The end of the boss: light breaks out of its cracks until it bursts.

signal burst
signal over

const LIGHT_SHADER := preload("res://game/feedback/boss_light.gdshader")
const LIGHT_COLOR := Color(1.0, 0.55, 0.2)
const HEART_HEIGHT := 1.7
const LIGHT_SIZE := 13.0
## In game time, in step with the body's own last movement.
const BURST_SECONDS := 1.4
const AFTERGLOW_SECONDS := 0.9
const REACH := 8.0
const CHIPS := 40
const CHIP_COLOR := Color(0.16, 0.15, 0.2)

var _golem: EmberGolem


static func create(golem: EmberGolem) -> GolemFall:
	var effect := GolemFall.new()
	effect._golem = golem
	return effect


func _ready() -> void:
	global_position = _golem.global_position
	_golem.fall()
	var rays := MeshInstance3D.new()
	rays.mesh = QuadMesh.new()
	rays.material_override = SpecialEffect.shader_material(LIGHT_SHADER, LIGHT_COLOR)
	rays.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rays.position.y = HEART_HEIGHT
	rays.scale = Vector3.ONE * LIGHT_SIZE
	add_child(rays)
	var light := OmniLight3D.new()
	light.light_color = LIGHT_COLOR
	light.light_energy = 0.0
	light.omni_range = 14.0
	light.position.y = HEART_HEIGHT
	add_child(light)
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, rays.material_override, &"power", 0.0, 1.0, BURST_SECONDS)
	tween.parallel().tween_property(light, "light_energy", 6.0 * Preferences.flash_share, BURST_SECONDS).set_ease(Tween.EASE_IN)
	tween.tween_callback(_burst)
	SpecialEffect.tween_parameter(tween, rays.material_override, &"fade", 0.0, 1.0, AFTERGLOW_SECONDS * 0.6)
	tween.parallel().tween_property(light, "light_energy", 0.0, AFTERGLOW_SECONDS)
	tween.tween_callback(over.emit)
	tween.tween_callback(queue_free)


func _burst() -> void:
	var place := global_position
	add_sibling(_at(place, RemainsEffect.create(_golem.give_up_body(), Vector2.ZERO, LIGHT_COLOR)))
	_golem.queue_free()
	for height: float in [0.8, 1.8, 2.6]:
		add_sibling(_at(place + Vector3.UP * height, ShatterEffect.create(Vector2.ZERO, CHIP_COLOR, CHIPS)))
		add_sibling(_at(place + Vector3.UP * height, ShatterEffect.create(Vector2.ZERO, LIGHT_COLOR, CHIPS)))
	add_child(BlastEffect.create(REACH, LIGHT_COLOR))
	add_child(BlastEffect.create(REACH * 0.6, Color.WHITE))
	add_child(ScreenRipple.create(place))
	add_sibling(_at(place + Vector3.UP * 0.1, LightDust.create_around(REACH, LIGHT_COLOR)))
	add_sibling(_at(
		place + Vector3.UP * GroundScar.HEIGHT, GroundScar.create(BurstBeam.new(REACH * 0.7, 0), LIGHT_COLOR)
	))
	burst.emit()


func _at(place: Vector3, effect: Node3D) -> Node3D:
	effect.position = place
	return effect
