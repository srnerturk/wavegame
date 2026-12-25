class_name LightCrescent
extends MeshInstance3D
## Shows thrown light where the rules say it is, and the weapon that flies in it, if one does.

const SHADER := preload("res://game/feedback/crescent.gdshader")
const HEIGHT := 0.6
## How long the sickle and its streaks are, as a share of its width.
const LENGTH_SHARE := 0.9
## So that it bends over stairs.
const FACES := 12
const FADE_SECONDS := 0.16
const STUCK_LEAN := deg_to_rad(38.0)
const LIGHT_ENERGY := 2.5
const LIGHT_RANGE := 4.0
const LIGHT_HEIGHT := 0.6

var flight: FlyingBeam
var _relief: Relief
var _tier: int
## Null when only light has been thrown.
var _weapon: Node3D
var _light := OmniLight3D.new()


static func create(p_flight: FlyingBeam, relief: Relief, tier: int, weapon: PackedScene = null) -> LightCrescent:
	var crescent := LightCrescent.new()
	crescent.flight = p_flight
	crescent._relief = relief
	crescent._tier = tier
	if weapon:
		crescent._weapon = weapon.instantiate()
	return crescent


func _ready() -> void:
	var width := flight.move.width
	var plane := PlaneMesh.new()
	plane.size = Vector2(width * LENGTH_SHARE, width)
	plane.subdivide_width = FACES
	plane.subdivide_depth = FACES
	# The place of the rules is where its front is.
	plane.center_offset.x = -width * LENGTH_SHARE / 2.0
	mesh = plane
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("core_color", BeamEffect.core_color(_tier))
	material.set_shader_parameter("rim_color", BeamEffect.rim_color(_tier))
	material_override = material
	_light.light_color = BeamEffect.core_color(_tier)
	_light.light_energy = LIGHT_ENERGY * Preferences.flash_share
	_light.omni_range = LIGHT_RANGE
	_light.position.y = LIGHT_HEIGHT
	add_child(_light)
	if _weapon:
		ToonLook.dress(_weapon)
		add_child(_weapon)
	follow()


func follow() -> void:
	position = _relief.on_ground(flight.place, HEIGHT)
	rotation.y = -flight.direction.angle()
	if _weapon == null:
		return
	# Weapons point upwards, and this one leans while it is stuck in the floor.
	_weapon.rotation.z = -PI / 2.0 - (STUCK_LEAN if flight.is_stuck else 0.0)
	(material_override as ShaderMaterial).set_shader_parameter("fade", 1.0 if flight.is_stuck else 0.0)


func burn_out() -> void:
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, material_override, &"fade", 0.0, 1.0, FADE_SECONDS)
	tween.parallel().tween_property(_light, "light_energy", 0.0, FADE_SECONDS)
	tween.tween_callback(queue_free)
