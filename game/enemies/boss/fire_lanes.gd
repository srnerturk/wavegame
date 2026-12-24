class_name FireLanes
extends BurningGround
## Parallel lanes of fire across the whole hall, with safe ground between them.

const HALL := Vector2(20.0, 14.0)
const WIDTH := 1.5
const SPACING := 4.0
const FLAMES_PER_METRE := 3.0

var _is_across := false
## Where the middle of each lane lies, on the axis they are lined up on.
var _places: Array[float] = []
var _marks: Array[DangerMark] = []

@onready var _flames: CPUParticles3D = $Flames
@onready var _light: OmniLight3D = $Light


## One lane runs under the given place. Lanes across run from side to side, the others from the
## door to the entrance.
func lay(under: Vector2, is_across: bool) -> void:
	_is_across = is_across
	var place := under.y if is_across else under.x
	var edge := (HALL.y if is_across else HALL.x) / 2.0
	var next := place - floorf((place + edge) / SPACING) * SPACING
	while next < edge:
		_places.append(next)
		next += SPACING


func _ready() -> void:
	_light.hide()
	_flames.emitting = false
	for place in _places:
		var mark := DangerMark.new()
		mark.shape = FloorSeal.Shape.LANE
		mark.size = Vector2(_length(), WIDTH)
		mark.transform = _lie_at(place, DangerMark.HEIGHT)
		add_child(mark)
		_marks.append(mark)


func covers(place: Vector2) -> bool:
	var at := place.y if _is_across else place.x
	return _places.any(func(lane: float) -> bool: return absf(at - lane) <= WIDTH / 2.0)


func _show_warning(progress: float) -> void:
	for mark in _marks:
		mark.progress = progress


func _ignite() -> void:
	for place in _places:
		var flames: CPUParticles3D = _flames.duplicate()
		flames.amount = roundi(_length() * FLAMES_PER_METRE)
		flames.emission_box_extents = Vector3(_length() / 2.0, 0.05, WIDTH / 2.0 - 0.15)
		flames.transform = _lie_at(place, 0.1)
		add_child(flames)
		flames.emitting = true
		var light: OmniLight3D = _light.duplicate()
		light.position = flames.position + Vector3.UP
		light.show()
		add_child(light)


func _length() -> float:
	return HALL.x if _is_across else HALL.y


func _lie_at(place: float, height: float) -> Transform3D:
	if _is_across:
		return Transform3D(Basis.IDENTITY, Vector3(0.0, height, place))
	return Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(place, height, 0.0))
