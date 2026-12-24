class_name BurningFlames
extends CPUParticles3D
## Light fire: on an enemy as long as it burns, or thrown up once by a wave.
## Pale gold, because orange is kept for fire that hurts the player.

const LIFE_SECONDS := 0.55
const AMOUNT := 16

var _seconds: float


static func create(seconds: float, body_radius: float) -> BurningFlames:
	var flames := BurningFlames.new()
	flames._seconds = seconds
	flames.amount = AMOUNT
	flames.emission_shape = EMISSION_SHAPE_SPHERE
	flames.emission_sphere_radius = body_radius
	flames.position.y = body_radius
	flames._size(body_radius / 0.4)
	return flames


static func create_burst(places: PackedVector3Array) -> BurningFlames:
	var flames := BurningFlames.new()
	flames._seconds = SpellEffect.SPREAD_SECONDS
	flames.amount = places.size()
	flames.emission_shape = EMISSION_SHAPE_POINTS
	flames.emission_points = places
	flames._size(1.6)
	return flames


func _size(factor: float) -> void:
	scale_amount_min = 2.0 * factor
	scale_amount_max = 4.5 * factor


func _ready() -> void:
	mesh = LightDust.mote_mesh()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lifetime = LIFE_SECONDS
	lifetime_randomness = 0.4
	local_coords = false
	direction = Vector3.UP
	spread = 12.0
	gravity = Vector3(0.0, 3.0, 0.0)
	initial_velocity_min = 1.0
	initial_velocity_max = 2.4
	scale_amount_curve = ShatterEffect.shrinking_curve()
	color_ramp = _cooling()
	emitting = true
	var tween := create_tween()
	tween.tween_callback(set_emitting.bind(false)).set_delay(_seconds)
	tween.tween_callback(queue_free).set_delay(LIFE_SECONDS)


## Nearly white at its foot, rose at its tip.
static func _cooling() -> Gradient:
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.95, 0.75))
	ramp.set_color(1, Color(0.5, 0.14, 0.2))
	ramp.add_point(0.4, Color(0.95, 0.68, 0.3))
	return ramp
