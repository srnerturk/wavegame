class_name ReloadGlints
extends Node3D
## The pistol takes in light: what has burnt out falls to the floor, then glint after glint flies into the
## drum. A star says that it is ready.

const SHOTS := 6
const FALL_SECONDS := 0.5
const FLIGHT_SECONDS := 0.2
const AFTERGLOW_SECONDS := 0.25
const GLINT_SIZE := 0.55
const READY_SIZE := 1.5
const FROM_RADIUS := 0.8

var _bearer: Player
var _seconds: float
var _color: Color


static func create(bearer: Player, seconds: float, tier := 0) -> ReloadGlints:
	var glints := ReloadGlints.new()
	glints._bearer = bearer
	glints._seconds = seconds
	glints._color = BeamEffect.rim_color(tier)
	return glints


func _ready() -> void:
	_follow()
	add_child(_falling())
	for i in SHOTS:
		var arrival := _seconds * (i + 1.0) / SHOTS
		create_tween().tween_callback(_send_glint).set_delay(maxf(0.0, arrival - FLIGHT_SECONDS))
	var tween := create_tween()
	tween.tween_interval(_seconds)
	tween.tween_callback(_shine)
	tween.tween_interval(AFTERGLOW_SECONDS)
	tween.tween_callback(queue_free)


func _process(_delta: float) -> void:
	_follow()


func _follow() -> void:
	global_position = WeaponHand.place_of(_bearer)


func _falling() -> CPUParticles3D:
	var husks := CPUParticles3D.new()
	var splinter := PrismMesh.new()
	splinter.size = Vector3(0.05, 0.16, 0.05)
	splinter.material = SpecialEffect.light_material(_color)
	husks.mesh = splinter
	husks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	husks.local_coords = false
	husks.amount = SHOTS
	husks.lifetime = FALL_SECONDS
	husks.one_shot = true
	husks.explosiveness = 0.7
	husks.direction = Vector3.UP
	husks.spread = 40.0
	husks.gravity = Vector3.DOWN * 9.0
	husks.initial_velocity_min = 1.0
	husks.initial_velocity_max = 2.0
	husks.angular_velocity_min = -500.0
	husks.angular_velocity_max = 500.0
	husks.scale_amount_curve = ShatterEffect.shrinking_curve()
	husks.emitting = true
	return husks


## It comes from anywhere around, a little from above.
func _send_glint() -> void:
	var glint := _star(GLINT_SIZE)
	glint.position = Ground.to_world(Vector2.from_angle(randf() * TAU) * FROM_RADIUS, randf_range(0.2, 0.8))
	var tween := create_tween()
	tween.tween_property(glint, "position", Vector3.ZERO, FLIGHT_SECONDS).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(glint.queue_free)


func _shine() -> void:
	SpecialEffect.tween_parameter(
		create_tween(), _star(READY_SIZE).material_override, &"fade", 0.0, 1.0, AFTERGLOW_SECONDS)


func _star(size: float) -> MeshInstance3D:
	var star := MeshInstance3D.new()
	star.mesh = QuadMesh.new()
	star.material_override = SpecialEffect.shader_material(SparkEffect.STAR_SHADER, _color)
	star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	star.scale = Vector3.ONE * size
	add_child(star)
	return star
