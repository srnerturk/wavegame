class_name CandleLight
extends OmniLight3D
## Light that wavers a little, like a flame, with sparks rising from the wicks.

const WAVER := 0.12
const SPARKS := 5
const SPARK_SECONDS := 1.8
## Pale, because orange is kept for fire that hurts.
const SPARK_COLOR := Color(1.0, 0.86, 0.55)

var _seconds := randf() * 100.0

@onready var _energy := light_energy


func _ready() -> void:
	var sparks := CPUParticles3D.new()
	sparks.mesh = LightDust.mote_mesh()
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sparks.amount = SPARKS
	sparks.lifetime = SPARK_SECONDS
	sparks.lifetime_randomness = 0.5
	sparks.preprocess = SPARK_SECONDS
	sparks.color = SPARK_COLOR
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = 0.25
	sparks.direction = Vector3.UP
	sparks.spread = 25.0
	sparks.gravity = Vector3(0.0, 0.25, 0.0)
	sparks.initial_velocity_min = 0.2
	sparks.initial_velocity_max = 0.6
	sparks.scale_amount_min = 0.3
	sparks.scale_amount_max = 0.6
	sparks.scale_amount_curve = ShatterEffect.shrinking_curve()
	add_child(sparks)


func _process(delta: float) -> void:
	_seconds += delta
	var waver := sin(_seconds * 7.3) * 0.5 + sin(_seconds * 12.7 + 1.3) * 0.3 + sin(_seconds * 23.1) * 0.2
	light_energy = _energy * (1.0 + WAVER * waver)
