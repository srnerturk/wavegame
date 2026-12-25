class_name CandleLight
extends OmniLight3D
## Light that wavers a little, like a flame, with sparks rising from the wicks.

const WAVER := 0.12
const FADE_SECONDS := 0.4
const SPARKS := 5
const SPARK_SECONDS := 1.8
## Pale, because orange is kept for fire that hurts.
const SPARK_COLOR := Color(1.0, 0.86, 0.55)

## How high it burns when it is lit.
var strength := 1.0

var _seconds := randf() * 100.0
## How far it is lit.
var _share := 1.0
var _sparks := CPUParticles3D.new()
var _tween: Tween

@onready var _energy := light_energy


func _ready() -> void:
	_sparks.mesh = LightDust.mote_mesh()
	_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sparks.amount = SPARKS
	_sparks.lifetime = SPARK_SECONDS
	_sparks.lifetime_randomness = 0.5
	_sparks.preprocess = SPARK_SECONDS
	_sparks.color = SPARK_COLOR
	_sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_sparks.emission_sphere_radius = 0.25
	_sparks.direction = Vector3.UP
	_sparks.spread = 25.0
	_sparks.gravity = Vector3(0.0, 0.25, 0.0)
	_sparks.initial_velocity_min = 0.2
	_sparks.initial_velocity_max = 0.6
	_sparks.scale_amount_min = 0.3
	_sparks.scale_amount_max = 0.6
	_sparks.scale_amount_curve = ShatterEffect.shrinking_curve()
	add_child(_sparks)


func go_out() -> void:
	_sparks.emitting = false
	_fade_to(0.0)


func light_up() -> void:
	_sparks.emitting = true
	_fade_to(1.0)


func _process(delta: float) -> void:
	_seconds += delta
	var waver := sin(_seconds * 7.3) * 0.5 + sin(_seconds * 12.7 + 1.3) * 0.3 + sin(_seconds * 23.1) * 0.2
	light_energy = _energy * strength * _share * (1.0 + WAVER * waver)


func _fade_to(share: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "_share", share, FADE_SECONDS)
