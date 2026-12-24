class_name LightDust
extends CPUParticles3D
## Motes of light that hang in the air where a beam has passed.

const LIFE_SECONDS := 0.65
const HEIGHT := 0.6
const MOTE_SIZE := 0.16
const AMOUNT := 8
const AMOUNT_PER_METRE := 2.0
const FINISHER_FACTOR := 3.0
const SPECIAL_AMOUNT := 80
const POINTS := 48
## Most motes come from the bright rim, not from the faint inside.
const INNERMOST := 0.45

static var _mote: QuadMesh


static func amount_for(beam: Beam, is_special: bool) -> int:
	if is_special:
		return SPECIAL_AMOUNT
	var plain := AMOUNT + beam.reach * AMOUNT_PER_METRE
	return roundi(plain * (FINISHER_FACTOR if beam.is_finisher else 1.0))


static func create(beam: Beam, along: Vector2, dust_color: Color, is_special: bool) -> LightDust:
	var places := PackedVector3Array()
	for i in POINTS:
		places.append(Ground.to_world(_place_in(beam, along), HEIGHT))
	return _create(places, amount_for(beam, is_special), dust_color)


static func create_around(radius: float, dust_color: Color) -> LightDust:
	var places := PackedVector3Array()
	for i in POINTS:
		places.append(Ground.to_world(Vector2.from_angle(randf() * TAU) * radius * sqrt(randf()), 0.1))
	return _create(places, SPECIAL_AMOUNT, dust_color)


static func _create(places: PackedVector3Array, count: int, dust_color: Color) -> LightDust:
	var dust := LightDust.new()
	dust.emission_points = places
	dust.amount = count
	dust.color = dust_color
	return dust


func _ready() -> void:
	mesh = mote_mesh()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lifetime = LIFE_SECONDS
	lifetime_randomness = 0.5
	one_shot = true
	explosiveness = 0.9
	emission_shape = EMISSION_SHAPE_POINTS
	direction = Vector3.UP
	spread = 50.0
	gravity = Vector3(0.0, 1.5, 0.0)
	initial_velocity_min = 0.3
	initial_velocity_max = 1.6
	damping_min = 1.0
	damping_max = 2.0
	scale_amount_min = 0.35
	scale_amount_max = 1.0
	scale_amount_curve = _twinkle()
	emitting = true


static func _place_in(beam: Beam, along: Vector2) -> Vector2:
	if beam is LineBeam:
		var side := along.orthogonal() * (beam as LineBeam).width * randf_range(-0.5, 0.5)
		return along * beam.reach * randf() + side
	if beam is TwinBeam:
		var blade: PlacedBeam = (beam as TwinBeam).blades(Vector2.ZERO, along).pick_random()
		return _place_in(blade.beam, blade.direction)
	var half := PI
	if beam is ArcBeam:
		half = deg_to_rad((beam as ArcBeam).arc_degrees) / 2.0
	return along.rotated(randf_range(-half, half)) * beam.reach * randf_range(INNERMOST, 1.0)


## A soft point of light that always faces the camera.
static func mote_mesh() -> QuadMesh:
	if _mote:
		return _mote
	var soft := GradientTexture2D.new()
	soft.gradient = Gradient.new()
	soft.gradient.set_color(0, Color.WHITE)
	soft.gradient.set_color(1, Color.BLACK)
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(1.0, 0.5)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = soft
	_mote = QuadMesh.new()
	_mote.size = Vector2.ONE * MOTE_SIZE
	_mote.material = material
	return _mote


static func _twinkle() -> Curve:
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.4))
	curve.add_point(Vector2(0.25, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	return curve
