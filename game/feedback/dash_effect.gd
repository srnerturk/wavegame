class_name DashEffect
extends Node3D
## A gust: the air breaks where the knight leaps, wind streaks run along, and pale images stay
## behind for a moment.

const WIND := Color(0.62, 0.9, 1.0)
const IMAGES := 4
const IMAGE_SECONDS := 0.32
const SECONDS := Dash.ACTIVE_SECONDS + 0.45
const RING_RADIUS := 1.3
const STREAKS := 26
const STREAK_SIZE := Vector3(0.03, 1.5, 0.03)
const STREAK_SECONDS := 0.28
const IMAGE_SHADER := preload("res://game/feedback/afterimage.gdshader")

var _bearer: Player
var _direction: Vector2
var _streaks := CPUParticles3D.new()


static func create(bearer: Player, direction: Vector2) -> DashEffect:
	var effect := DashEffect.new()
	effect._bearer = bearer
	effect._direction = direction
	return effect


func _ready() -> void:
	global_position = _bearer.global_position
	var ring := BlastEffect.create(RING_RADIUS, WIND)
	ring.position.y = 0.1
	add_child(ring)
	_blow()
	var images := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in IMAGES:
		images.tween_callback(_leave_image)
		images.tween_interval(Dash.ACTIVE_SECONDS / IMAGES)
	images.tween_callback(_streaks.set_emitting.bind(false))
	create_tween().tween_callback(queue_free).set_delay(SECONDS)


func _process(_delta: float) -> void:
	_streaks.global_position = _bearer.global_position + Vector3.UP * 0.75


func _leave_image() -> void:
	var image := _bearer.copy_pose()
	add_child(image)
	image.global_transform = _bearer.pose_transform()
	var material := SpecialEffect.shader_material(IMAGE_SHADER, WIND)
	for mesh: MeshInstance3D in image.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, material, &"fade", 0.0, 1.0, IMAGE_SECONDS)
	tween.tween_callback(image.hide)


func _blow() -> void:
	var streak := BoxMesh.new()
	streak.size = STREAK_SIZE
	streak.material = SpecialEffect.light_material(WIND)
	_streaks.mesh = streak
	_streaks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_streaks.amount = STREAKS
	_streaks.lifetime = STREAK_SECONDS
	_streaks.local_coords = false
	_streaks.particle_flag_align_y = true
	_streaks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_streaks.emission_sphere_radius = 0.6
	_streaks.direction = Ground.to_world(_direction)
	_streaks.spread = 3.0
	_streaks.gravity = Vector3.ZERO
	_streaks.initial_velocity_min = 4.0
	_streaks.initial_velocity_max = 11.0
	_streaks.scale_amount_min = 0.4
	_streaks.scale_amount_max = 1.0
	_streaks.scale_amount_curve = ShatterEffect.shrinking_curve()
	add_child(_streaks)
