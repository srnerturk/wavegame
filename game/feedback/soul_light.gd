class_name SoulLight
extends Node3D
## The light an enemy held. It rises from the body and flies to a candle.

const SECONDS := 0.75
const FADE_SECONDS := 0.5
const COLOR := Color(1.0, 0.86, 0.55)
const SIZE := 5.0
const TAIL_MOTES := 26
## How high it swings on its way, and how far to the side.
const RISE := 2.6
const SWAY := 1.4

var _goal: Vector3
var _arrived: Callable


static func create(goal: Vector3, arrived: Callable) -> SoulLight:
	var light := SoulLight.new()
	light._goal = goal
	light._arrived = arrived
	return light


func _ready() -> void:
	var heart := MeshInstance3D.new()
	heart.mesh = LightDust.mote_mesh().duplicate(true)
	var glow := (heart.mesh as QuadMesh).material as StandardMaterial3D
	glow.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	glow.billboard_keep_scale = true
	glow.vertex_color_use_as_albedo = false
	glow.albedo_color = COLOR
	heart.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	heart.scale = Vector3.ONE * SIZE
	add_child(heart)
	var tail := _tail()
	add_child(tail)
	tail.emitting = true
	var start := global_position
	var middle := (start + _goal) / 2.0 + Vector3(randf_range(-SWAY, SWAY), RISE, randf_range(-SWAY, SWAY))
	var tween := create_tween()
	tween.tween_method(func(share: float) -> void:
		global_position = start.lerp(middle, share).lerp(middle.lerp(_goal, share), share), 0.0, 1.0, SECONDS
	).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func() -> void:
		tail.emitting = false
		heart.hide()
		_arrived.call())
	tween.tween_interval(FADE_SECONDS)
	tween.tween_callback(queue_free)


func _tail() -> CPUParticles3D:
	var tail := CPUParticles3D.new()
	tail.mesh = LightDust.mote_mesh()
	tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tail.local_coords = false
	tail.amount = TAIL_MOTES
	tail.lifetime = FADE_SECONDS
	tail.color = COLOR
	tail.spread = 180.0
	tail.gravity = Vector3.ZERO
	tail.initial_velocity_max = 0.35
	tail.scale_amount_min = 0.5
	tail.scale_amount_max = 1.5
	var dwindle := Curve.new()
	dwindle.add_point(Vector2(0.0, 1.0))
	dwindle.add_point(Vector2(1.0, 0.0))
	tail.scale_amount_curve = dwindle
	return tail
