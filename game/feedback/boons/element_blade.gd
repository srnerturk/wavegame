class_name ElementBlade
extends BoonEffect
## A mighty blow carries an element: flames, crystals or lightning stand along the way of the beam and
## nowhere else. BeamEffect draws the beam itself.

const SECONDS := 0.95
## The element follows the blade from one end of its sweep to the other.
const SWEEP_SECONDS := 0.12
const PER_METRE := 1.7
const MOST := 26
const FLAME_HEIGHT := 1.35
const FLAME_SECONDS := 0.6
const SPINE_HEIGHT := 0.85
const SPINE_SECONDS := 0.5
const BOLT_SECONDS := 0.36
const BOLT_HEIGHT := 0.7
const FLOOR_SECONDS := 0.85
## The part of a sweep that strikes hardest, as a share of its reach.
const INNERMOST := 0.62
const OUTERMOST := 0.94
## How bright flames, crystals or lightning are on average, floor and all.
const BRIGHTNESS := 0.25
const FAINTEST := 0.4
## All beams beside the weapon's own share so many flames, and theirs are lower.
const MOST_WEAKER := 24
const WEAKER_HEIGHT := 0.7

var _element: Boon.Element
var _beam: Beam
var _direction: Vector2
var _most := MOST
var _height := 1.0
var _is_weaker := false


func _init(element: Boon.Element, placed: PlacedBeam) -> void:
	_element = element
	_beam = placed.beam
	_direction = placed.direction


## One of so many beams that came out of the weapon's own. It brings no light.
func as_weaker(count: int) -> ElementBlade:
	_is_weaker = true
	_height = WEAKER_HEIGHT
	_most = maxi(3, MOST_WEAKER / count)
	return self


func _ready() -> void:
	var share := SharedLight.claim(
		self, SharedLight.area_of(_beam) * BRIGHTNESS, FLAME_SECONDS * 0.7, FAINTEST)
	var length := BeamMesh.size_of(_beam).x
	var wanted := roundi((length * PER_METRE + 4.0) * share)
	var spots := spots_in(_beam, _direction, clampi(wanted, mini(6, _most), _most))
	match _element:
		Boon.Element.FIRE:
			add_child(LightFlames.create(spots, FLAME_HEIGHT * _height, FLAME_SECONDS))
			_mark_floor()
		Boon.Element.ICE:
			add_child(FrostSpines.create(spots, SPINE_HEIGHT * _height, SPINE_SECONDS))
			_mark_floor()
		Boon.Element.SPARK:
			_run_bolts()
	if not _is_weaker:
		_flash_light(COLORS[_element], _beam.reach)
	_end_after(SECONDS)


## Places inside the beam, seen from where it begins. z is when the blade has come there, in seconds.
static func spots_in(beam: Beam, direction: Vector2, count: int) -> Array[Vector3]:
	var spots: Array[Vector3] = []
	if beam is TwinBeam:
		for part in (beam as TwinBeam).blades(Vector2.ZERO, direction):
			spots.append_array(spots_in(part.beam, part.direction, ceili(count / 2.0)))
		return spots
	for i in count:
		var share := (i + randf()) / count
		var place := _place_in(beam, direction, share)
		spots.append(Vector3(place.x, place.y, share * SWEEP_SECONDS))
	return spots


static func _place_in(beam: Beam, direction: Vector2, share: float) -> Vector2:
	if beam is LineBeam:
		var aside := (beam as LineBeam).width * randf_range(-0.42, 0.42)
		return direction * beam.reach * lerpf(0.1, 1.0, share) + direction.orthogonal() * aside
	var degrees := (beam as ArcBeam).arc_degrees if beam is ArcBeam else 360.0
	var inner := maxf(INNERMOST, (beam as RingBeam).inner_reach / beam.reach if beam is RingBeam else 0.0)
	var out := lerpf(inner, OUTERMOST, randf()) if inner < OUTERMOST else inner
	return direction.rotated(deg_to_rad(degrees) * (share - 0.5)) * beam.reach * out


func _mark_floor() -> void:
	for sheet in _lay_sheets(FLOOR_HEIGHT, floor_material.bind(_element)):
		var material: ShaderMaterial = sheet.material_override
		material.set_shader_parameter("softness", _floor_softness())
		var tween := create_tween()
		SpecialEffect.tween_parameter(tween, material, &"grown", 0.0, 1.0, SWEEP_SECONDS)
		SpecialEffect.tween_parameter(tween, material, &"fade", 0.0, 1.0, FLOOR_SECONDS - SWEEP_SECONDS)


## A blow all around has no ends where it could fade out.
func _floor_softness() -> Vector2:
	var goes_around := _beam is BurstBeam or _beam is RingBeam
	return Vector2(0.001 if goes_around else 0.7, 0.4)


func _run_bolts() -> void:
	for sheet in _lay_sheets(BOLT_HEIGHT, func(size: Vector2) -> ShaderMaterial: return arcs_material(size, 3, BOLT_SECONDS)):
		SpecialEffect.tween_parameter(
			create_tween(), sheet.material_override, &"seconds", 0.0, BOLT_SECONDS, BOLT_SECONDS)


## Sheets that cover exactly the beam. The material is made for their size in metres.
func _lay_sheets(height: float, material_for: Callable) -> Array[MeshInstance3D]:
	var sheets: Array[MeshInstance3D] = []
	if _beam is LineBeam:
		sheets.append(_lay_lane(_beam as LineBeam, _direction, height, material_for))
	elif _beam is TwinBeam:
		for part in (_beam as TwinBeam).blades(Vector2.ZERO, _direction):
			sheets.append(_lay_lane(part.beam as LineBeam, part.direction, height, material_for))
	else:
		var size := BeamMesh.size_of(_beam)
		sheets.append(_add_mesh(BeamMesh.build(_beam, _direction, 1.0), material_for.call(size), height))
	return sheets


func _lay_lane(line: LineBeam, direction: Vector2, height: float, material_for: Callable) -> MeshInstance3D:
	var plane := GroundPlane.new()
	plane.cover(Vector2(line.reach, line.width))
	plane.center_offset.x = line.reach / 2.0
	var sheet := _add_mesh(plane, material_for.call(plane.size), height)
	sheet.rotation.y = -direction.angle()
	return sheet
