class_name Scribe
extends RangedEnemy
## Writes down how the knight strikes, and strikes back in the same shape. An elite gives back two blows.

signal blow_struck(placed: PlacedBeam)
## It has just put something down in its book.
signal written

enum State { WATCHING, WINDING_UP, RECOVERING }

const WRITE := &"write"
const FIRST_WINDUP := 0.95
const NEXT_WINDUP := 0.75
## When the quill lands in its clip.
const LANDS_AT := 0.7
const RECOVERY_SECONDS := 1.5
## It stands where its blow reaches, but no farther away than this.
const REACH_SHARE := 0.75
const FARTHEST := 7.0
const NEAREST_SHARE := 0.45
const SIGN_SIZE := 0.55
const SIGN_TURNS_PER_SECOND := 0.3
const SIGN_COLOR := Color(0.65, 1.0, 0.78)

var _state := State.WATCHING
var _state_seconds := 0.0
## What stands in its book, the oldest first.
var _written: Array[Beam] = []
var _next := 0
var _blow: PlacedBeam
var _has_swung := false

@onready var _mark: BlowMark = $Mark
@onready var _sign: Node3D = $Sign


## The knight has struck.
func learn(blows: Array[Beam]) -> void:
	_written = blows
	_body.rest_in(WRITE)
	if not blows.is_empty():
		written.emit()


## Shows above its book which weapon it has copied.
func show_sign(weapon: PackedScene) -> void:
	if _sign.get_child_count() > 0:
		return
	var model: Node3D = weapon.instantiate()
	model.scale = Vector3.ONE * SIGN_SIZE
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = SpecialEffect.light_material(SIGN_COLOR)
	_sign.add_child(model)


func _act(delta: float) -> void:
	_state_seconds += delta
	_sign.rotate_y(TAU * SIGN_TURNS_PER_SECOND * delta)
	match _state:
		State.WATCHING:
			_watch(delta)
		State.WINDING_UP:
			_wind_up()
		State.RECOVERING:
			if _state_seconds >= RECOVERY_SECONDS:
				_enter(State.WATCHING)


func _strikes_within(seconds: float) -> bool:
	return (
		_state == State.WINDING_UP
		and _state_seconds + seconds >= _windup()
		and _blow.covers(Ground.to_plane(prey.global_position), 0.0)
	)


func _watch(delta: float) -> void:
	if not _written.is_empty():
		farthest_distance = minf(_written[0].reach * REACH_SHARE, FARTHEST)
		nearest_distance = farthest_distance * NEAREST_SHARE
	if _take_position(delta) and not _written.is_empty():
		_next = 0
		attack_started.emit()
		_aim()


func _aim() -> void:
	facing = _offset_to_prey().normalized()
	_blow = PlacedBeam.new(_written[_next], Ground.to_plane(global_position), facing)
	_mark.announce(_blow)
	_has_swung = false
	_enter(State.WINDING_UP)


func _wind_up() -> void:
	_mark.progress = _state_seconds / _windup()
	_threaten(_mark.progress)
	if not _has_swung and _state_seconds >= _windup() - LANDS_AT:
		_has_swung = true
		_body.play(ATTACK)
	if _state_seconds < _windup():
		return
	_mark.hide()
	_calm_down()
	blow_struck.emit(_blow)
	if _blow.covers(Ground.to_plane(prey.global_position), 0.0):
		struck_prey.emit()
	_next += 1
	if _next < _written.size():
		_aim()
	else:
		_enter(State.RECOVERING)


func _windup() -> float:
	return FIRST_WINDUP if _next == 0 else NEXT_WINDUP


func _enter(state: State) -> void:
	_state = state
	_state_seconds = 0.0
