class_name StillSnowEffect
extends BoonEffect
## One great snowflake opens on the floor, and for a breath the snow hangs still in the air.

const SECONDS := 1.6
const SPREAD_SECONDS := 0.3
const STAY_SECONDS := 0.45
const SHADER := preload("res://game/feedback/boons/still_snow.gdshader")
const ARMS := 6
## The arms of the shader begin here.
const FIRST_ARM := -0.2
const SPINE_HEIGHT := 0.6
const FLAKES := 60
const FLAKE_HEIGHT := 1.2

var _reach: float


func _init(reach: float) -> void:
	_reach = reach


func _ready() -> void:
	var plane := GroundPlane.new()
	plane.cover(Vector2.ONE * _reach * 2.0)
	var material := SpecialEffect.shader_material(SHADER, SpellEffect.ICE)
	material.set_shader_parameter("reach", _reach)
	_add_mesh(plane, material, SpellEffect.FLOOR_HEIGHT)
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, material, &"grown", 0.0, 1.0, SPREAD_SECONDS).set_ease(Tween.EASE_OUT)
	tween.tween_interval(STAY_SECONDS)
	SpecialEffect.tween_parameter(tween, material, &"fade", 0.0, 1.0, SECONDS - SPREAD_SECONDS - STAY_SECONDS)
	add_child(FrostSpines.create(_tips(), SPINE_HEIGHT, SPREAD_SECONDS + STAY_SECONDS))
	add_child(_hanging_snow())
	_flash_light(SpellEffect.ICE, _reach)
	_end_after(SECONDS)


## A few crystals at the end of every arm.
func _tips() -> Array[Vector3]:
	var spots: Array[Vector3] = []
	for arm in ARMS:
		for share: float in [0.8, 0.88, 0.95]:
			var place := Vector2.from_angle(FIRST_ARM + TAU * arm / ARMS + randf_range(-0.05, 0.05)) * _reach * share
			spots.append(Vector3(place.x, place.y, share * SPREAD_SECONDS))
	return spots


func _hanging_snow() -> CPUParticles3D:
	var snow := CPUParticles3D.new()
	snow.mesh = LightDust.mote_mesh()
	snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	snow.amount = FLAKES
	snow.lifetime = SECONDS - 0.2
	snow.one_shot = true
	snow.explosiveness = 0.95
	snow.color = Color(0.8, 0.95, 1.0)
	snow.position.y = FLAKE_HEIGHT
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(_reach * 0.65, FLAKE_HEIGHT * 0.8, _reach * 0.65)
	snow.gravity = Vector3.DOWN * 0.15
	snow.initial_velocity_max = 0.1
	snow.scale_amount_min = 0.35
	snow.scale_amount_max = 1.0
	snow.scale_amount_curve = ShatterEffect.shrinking_curve()
	snow.emitting = true
	return snow
