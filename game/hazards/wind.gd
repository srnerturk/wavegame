class_name Wind
extends TimedHazard
## A gust that sweeps a part of the room towards its +X. It hurts nobody, but takes everybody along.
## Its pennants and the dust it carries tell of it before it comes.

const SPEED := 2.6
const STREAK_SPEED := 13.0
const STREAK_COLOR := Color(0.86, 0.84, 1.0, 0.3)
const STREAKS_PER_SQUARE_METRE := 0.22
const STREAK_HEIGHT := 1.1
const STREAK_SECONDS := 0.5

@export var area := Vector2(24.0, 16.0)
## They hang in the room and turn with the wind.
@export var pennants: Array[Pennant] = []

@onready var _streaks: CPUParticles3D = $Streaks
@onready var _shape: CollisionShape3D = $Shape


func _ready() -> void:
	var box := BoxShape3D.new()
	box.size = Vector3(area.x, 1.0, area.y)
	_shape.shape = box
	_prepare_streaks()
	for pennant in pennants:
		pennant.global_rotation.y = global_rotation.y
	super()


## The wind strikes nobody. It pushes.
func _strike_overlapping(_may_strike: Callable) -> void:
	var step := _direction() * SPEED * get_physics_process_delta_time()
	for body in get_overlapping_bodies():
		if body is Player:
			(body as Player).drag_along(step)
		elif body is Enemy:
			(body as Enemy).blow_along(step)


func _direction() -> Vector2:
	return Ground.to_plane(global_basis.x).normalized()


func _show_phase(shown: HazardCycle.Phase) -> void:
	_streaks.emitting = shown == HazardCycle.Phase.OPEN
	for pennant in pennants:
		match shown:
			HazardCycle.Phase.WARNING:
				pennant.tighten(warning_seconds)
			HazardCycle.Phase.CLOSED:
				pennant.droop()


func _prepare_streaks() -> void:
	var air := StandardMaterial3D.new()
	air.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	air.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	air.cull_mode = BaseMaterial3D.CULL_DISABLED
	air.albedo_color = STREAK_COLOR
	var streak := QuadMesh.new()
	streak.size = Vector2(1.3, 0.025)
	streak.material = air
	_streaks.mesh = streak
	_streaks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_streaks.amount = roundi(area.x * area.y * STREAKS_PER_SQUARE_METRE)
	_streaks.lifetime = STREAK_SECONDS
	_streaks.position.y = STREAK_HEIGHT
	_streaks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_streaks.emission_box_extents = Vector3(area.x / 2.0, 0.9, area.y / 2.0)
	_streaks.direction = Vector3.RIGHT
	_streaks.spread = 2.0
	_streaks.gravity = Vector3.ZERO
	_streaks.initial_velocity_min = STREAK_SPEED * 0.7
	_streaks.initial_velocity_max = STREAK_SPEED
	_streaks.local_coords = true
