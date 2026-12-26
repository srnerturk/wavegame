class_name ArrowEmber
extends Node3D
## Heat that gathers at the tip of an arrow until it flies. It shows which way.

const TIP := Vector3(0.0, 0.7, 0.0)
const STAR_SIZE := 1.5
const FLARES_FROM := 0.6
const FLARE := 1.5
const SPARKS := 14
const GATHERS_FROM := 0.5
const GATHER_SECONDS := 0.35

## How soon it flies, from 0 to 1. Zero puts the ember out.
var share := 0.0:
	set(value):
		share = value
		visible = share > 0.0
		_sparks.emitting = visible
		_star.scale = Vector3.ONE * maxf(0.01, STAR_SIZE * share * lerpf(1.0, FLARE, smoothstep(FLARES_FROM, 1.0, share)))

var _star := MeshInstance3D.new()
var _sparks := CPUParticles3D.new()


func _init() -> void:
	position = TIP
	_star.mesh = QuadMesh.new()
	_star.material_override = SpecialEffect.shader_material(SparkEffect.STAR_SHADER, BlastEffect.DANGER_COLOR)
	_star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_star)
	_draw_sparks_in()
	share = 0.0


## They are born around the tip and fall into it.
func _draw_sparks_in() -> void:
	var glint := BoxMesh.new()
	glint.size = Vector3.ONE * 0.05
	glint.material = SpecialEffect.light_material(BlastEffect.DANGER_COLOR)
	_sparks.mesh = glint
	_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sparks.amount = SPARKS
	_sparks.lifetime = GATHER_SECONDS
	_sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
	_sparks.emission_sphere_radius = GATHERS_FROM
	_sparks.gravity = Vector3.ZERO
	_sparks.radial_accel_min = -2.0 * GATHERS_FROM / (GATHER_SECONDS * GATHER_SECONDS)
	_sparks.radial_accel_max = _sparks.radial_accel_min
	add_child(_sparks)
