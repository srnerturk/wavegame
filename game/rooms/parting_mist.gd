class_name PartingMist
extends Node3D
## The mist over the floor of a room. Blows drive it apart, and it flows back.

## How many clearings the shader knows at once.
const MOST := 8
const OPENING_SECONDS := 0.09
const SECONDS := 3.2
## A burst opens this much further with every ring.
const RINGS: Array[float] = [1.0, 1.7, 2.4]
const RING_SECONDS := 0.11
## A lane of light is as long as a few round clearings.
const LANE := [0.25, 0.6, 0.92]


class Clearing:
	var place: Vector2
	var radius: float
	var age := 0.0

	func _init(p_place: Vector2, p_radius: float, delay := 0.0) -> void:
		place = p_place
		radius = p_radius
		age = -delay

	func openness() -> float:
		return clampf(age / OPENING_SECONDS, 0.0, 1.0) * (1.0 - smoothstep(SECONDS * 0.2, SECONDS, age))


@export var sheets: Array[MeshInstance3D] = []

var is_whole: bool:
	get:
		return _clearings.is_empty()

var _clearings: Array[Clearing] = []


func _process(delta: float) -> void:
	if is_whole:
		return
	for clearing in _clearings:
		clearing.age += delta
	_clearings.assign(_clearings.filter(func(one: Clearing) -> bool: return one.age < SECONDS))
	_show()


func part(place: Vector2, radius: float, delay := 0.0) -> void:
	if _clearings.size() == MOST:
		_clearings.pop_front()
	_clearings.append(Clearing.new(place, radius, delay))


## Ring by ring, each wider than the one before.
func burst(place: Vector2, radius: float) -> void:
	for i in RINGS.size():
		part(place, radius * RINGS[i], i * RING_SECONDS)


func follow_blow(placed: PlacedBeam) -> void:
	var beam := placed.beam
	if beam is LineBeam:
		for share: float in LANE:
			part(placed.origin + placed.direction * beam.reach * share, beam.reach * 0.24)
	elif beam is BurstBeam or beam is RingBeam:
		part(placed.origin, beam.reach)
	else:
		part(placed.origin + placed.direction * beam.reach * 0.5, beam.reach * 0.65)


func _show() -> void:
	var places := PackedVector4Array()
	places.resize(MOST)
	for i in _clearings.size():
		var clearing := _clearings[i]
		places[i] = Vector4(clearing.place.x, clearing.place.y, clearing.radius, clearing.openness())
	for sheet in sheets:
		((sheet.mesh as PlaneMesh).material as ShaderMaterial).set_shader_parameter("clearings", places)
