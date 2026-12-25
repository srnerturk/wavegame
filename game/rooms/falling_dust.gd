class_name FallingDust
extends CPUParticles3D
## Dust that trickles from an old vault through a whole room. Few and dim, so that it never hides a warning.

const GRAINS_PER_SQUARE_METRE := 0.12
const HEIGHT := 3.6
const SECONDS := 7.0
const COLOR := Color(0.5, 0.4, 0.27, 0.6)

@export var area := Vector2(20.0, 14.0)


func _ready() -> void:
	mesh = LightDust.mote_mesh()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	amount = roundi(area.x * area.y * GRAINS_PER_SQUARE_METRE)
	lifetime = SECONDS
	preprocess = SECONDS
	position.y = HEIGHT
	emission_shape = EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(area.x / 2.0, 0.4, area.y / 2.0)
	direction = Vector3.DOWN
	spread = 20.0
	gravity = Vector3.ZERO
	initial_velocity_min = 0.25
	initial_velocity_max = 0.5
	scale_amount_min = 0.25
	scale_amount_max = 0.5
	color = COLOR
	emitting = true
