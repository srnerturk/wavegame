class_name Snowstorm
extends CPUParticles3D
## Snow driven across the whole room. Streaks as pale and thin as these hide no warning.

signal calmed

const AREA := Vector2(34.0, 24.0)
const HEIGHT := 3.5
const FLAKES := 420
const SECONDS := 1.3
const CALM_SECONDS := 1.0
const WIND := Vector3(1.0, -0.22, 0.35)


func _ready() -> void:
	top_level = true
	global_position = Vector3.UP * HEIGHT
	var streak := QuadMesh.new()
	streak.size = Vector2(0.035, 0.9)
	streak.material = SpecialEffect.light_material(Snowfall.FLAKE_COLOR * Color(1, 1, 1, 0.55))
	mesh = streak
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The long side of each streak points the way it flies.
	particle_flag_align_y = true
	amount = FLAKES
	lifetime = SECONDS
	randomness = 1.0
	emission_shape = EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(AREA.x / 2.0, HEIGHT, AREA.y / 2.0)
	direction = WIND
	spread = 6.0
	gravity = Vector3.ZERO
	initial_velocity_min = 11.0
	initial_velocity_max = 17.0
	emitting = true


func calm() -> void:
	emitting = false
	calmed.emit()
	create_tween().tween_callback(queue_free).set_delay(CALM_SECONDS + SECONDS)
