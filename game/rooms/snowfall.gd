class_name Snowfall
extends CPUParticles3D
## Snow that drifts down over a whole room. Small and pale, so that it never hides a warning.

const HEIGHT := 7.0
const SECONDS := 5.5
const FLAKES_PER_SQUARE_METRE := 0.55
const FLAKE_COLOR := Color(0.62, 0.74, 0.95, 0.8)

@export var area := Vector2(30.0, 20.0)


func _ready() -> void:
	mesh = LightDust.mote_mesh()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	amount = roundi(area.x * area.y * FLAKES_PER_SQUARE_METRE)
	lifetime = SECONDS
	preprocess = SECONDS
	randomness = 1.0
	local_coords = true
	position.y = HEIGHT
	color = FLAKE_COLOR
	emission_shape = EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(area.x / 2.0, 0.5, area.y / 2.0)
	direction = Vector3(0.45, -1.0, 0.25)
	spread = 14.0
	gravity = Vector3.ZERO
	initial_velocity_min = 1.1
	initial_velocity_max = 1.9
	scale_amount_min = 0.3
	scale_amount_max = 0.75
	emitting = true
