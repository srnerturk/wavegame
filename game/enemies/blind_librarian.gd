class_name BlindLibrarian
extends Enemy
## Sees nothing and hears much. It walks to where it heard something and brings its book down there.

signal prey_crushed
signal ground_struck(center: Vector2, radius: float)
## It was listening into the silence until now.
signal ears_pricked

enum State { LISTENING, WALKING, WINDING_UP, WAVING, RECOVERING }

const REACH := 2.4
const RADIUS := 2.2
const WINDUP_SECONDS := 0.9
## It does not look forever for a place it cannot get to.
const LONGEST_WALK := 4.0
const RECOVERY_SECONDS := 1.2
## The second wave of an elite.
const WAVE_SECONDS := 0.65
const WAVE_RADIUS := 4.4
const LISTEN := &"listen"
const NOWHERE := Vector2.INF

var _state := State.LISTENING
var _state_seconds := 0.0
var _heard := NOWHERE
var _center := Vector2.ZERO
var _makes_waves := false
var _wave: PlacedBeam

@onready var _warning: DangerMark = $Warning
@onready var _mark: BlowMark = $Mark


func _ready() -> void:
	super()
	_warning.top_level = true
	_warning.cover_circle(RADIUS)
	_warning.hide()
	_body.rest_in(LISTEN)


func make_elite() -> void:
	super()
	_makes_waves = true


## The last noise counts. While it strikes it remembers it for later.
func hear(place: Vector2) -> void:
	var was_silent := _heard == NOWHERE
	_heard = place
	if was_silent:
		ears_pricked.emit()


func _act(delta: float) -> void:
	_state_seconds += delta
	match _state:
		State.LISTENING:
			if _heard != NOWHERE:
				_enter(State.WALKING)
		State.WALKING:
			_seek(delta)
		State.WINDING_UP:
			_warning.progress = _state_seconds / WINDUP_SECONDS
			_threaten(_warning.progress)
			if _state_seconds >= WINDUP_SECONDS:
				_warning.hide()
				_calm_down()
				_strike(_distance_to_center() <= RADIUS, RADIUS)
				_enter(State.WAVING if _makes_waves else State.RECOVERING)
		State.WAVING:
			_mark.progress = _state_seconds / WAVE_SECONDS
			if _state_seconds >= WAVE_SECONDS:
				_mark.hide()
				_strike(_wave.covers(Ground.to_plane(prey.global_position), 0.0), WAVE_RADIUS)
				_enter(State.RECOVERING)
		State.RECOVERING:
			if _state_seconds >= RECOVERY_SECONDS:
				_enter(State.LISTENING)


func _strikes_within(seconds: float) -> bool:
	match _state:
		State.WINDING_UP:
			return _state_seconds + seconds >= WINDUP_SECONDS and _distance_to_center() <= RADIUS
		State.WAVING:
			return (
				_state_seconds + seconds >= WAVE_SECONDS
				and _wave.covers(Ground.to_plane(prey.global_position), 0.0))
	return false


func _goal() -> Vector3:
	return super() if _heard == NOWHERE else Ground.to_world(_heard)


func _seek(delta: float) -> void:
	var way := _heard - Ground.to_plane(global_position)
	if way.length() > REACH and _state_seconds < LONGEST_WALK:
		_approach(delta)
		return
	facing = way.normalized() if way.length() > 0.1 else facing
	_center = Ground.to_plane(global_position) + way.limit_length(REACH)
	_heard = NOWHERE
	_warning.global_position = Ground.to_world(_center, DangerMark.HEIGHT)
	_enter(State.WINDING_UP)
	_start_attack()


func _strike(reaches_prey: bool, radius: float) -> void:
	ground_struck.emit(_center, radius)
	if reaches_prey:
		prey_crushed.emit()


func _distance_to_center() -> float:
	return Ground.to_plane(prey.global_position).distance_to(_center)


func _enter(state: State) -> void:
	_state = state
	_state_seconds = 0.0
	_warning.visible = state == State.WINDING_UP
	if state == State.WAVING:
		_wave = PlacedBeam.new(RingBeam.new(RADIUS, WAVE_RADIUS, 0), _center, facing)
		_mark.announce(_wave)
