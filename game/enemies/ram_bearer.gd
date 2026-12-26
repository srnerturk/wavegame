class_name RamBearer
extends Enemy
## Paws the floor and reddens, then runs straight ahead. Nothing but a wall stops it: at a broken edge it
## sways for a moment and falls.

signal run_started
## However it ended.
signal run_ended

enum State { CHASING, PAWING, RUNNING, SWAYING, DAZED, RECOVERING }

const CHARGES_WITHIN := 8.0
const PAWING_SECONDS := 0.8
## It still turns after its prey for this long, and then no more.
const AIMING_SECONDS := 0.5
const RUN_SPEED := 10.0
const LONGEST_RUN := 14.0
const LANE_WIDTH := 1.5
## Its shield goes ahead of it.
const HORNS := 0.9
const SWAYING_SECONDS := 0.55
const DAZED_SECONDS := 1.6
const RECOVERY_SECONDS := 0.9
const CHARGE := &"charge"
const TEETER := &"teeter"

var is_running: bool:
	get:
		return _state == State.RUNNING

## Nobody threw it over the edge.
var has_run_over: bool:
	get:
		return _state == State.SWAYING

var _state := State.CHASING
var _state_seconds := 0.0
var _has_struck := false

@onready var _own_mask := collision_mask


## Once it sways nothing saves it.
func throw_back(direction: Vector2) -> void:
	if has_run_over:
		return
	_enter(State.RECOVERING)
	super(direction)


func reel_in(center: Vector2) -> void:
	if has_run_over:
		return
	_enter(State.RECOVERING)
	super(center)


func _act(delta: float) -> void:
	_state_seconds += delta
	match _state:
		State.CHASING:
			if _offset_to_prey().length() <= CHARGES_WITHIN and _is_way_clear():
				_enter(State.PAWING)
			else:
				_approach(delta)
		State.PAWING:
			_threaten(_state_seconds / PAWING_SECONDS)
			if _state_seconds <= AIMING_SECONDS:
				_turn_towards(_offset_to_prey(), delta)
			if _state_seconds >= PAWING_SECONDS:
				_enter(State.RUNNING)
		State.RUNNING:
			_run_on(delta)
		State.SWAYING:
			if _state_seconds >= SWAYING_SECONDS:
				went_over.emit(edge)
		State.DAZED:
			if _state_seconds >= DAZED_SECONDS:
				_enter(State.CHASING)
		State.RECOVERING:
			_turn_towards(_offset_to_prey(), delta)
			if _state_seconds >= RECOVERY_SECONDS:
				_enter(State.CHASING)


func _strikes_within(seconds: float) -> bool:
	var seconds_to_run := 0.0
	if _state == State.PAWING:
		seconds_to_run = PAWING_SECONDS - _state_seconds
	elif _state != State.RUNNING or _has_struck:
		return false
	var offset := _offset_along_run()
	return (
		absf(offset.y) <= LANE_WIDTH / 2.0
		and offset.x >= 0.0 and offset.x <= LONGEST_RUN
		and seconds_to_run + maxf(0.0, offset.x - HORNS) / RUN_SPEED <= seconds
	)


func _run_on(delta: float) -> void:
	var collision := move_and_collide(Ground.to_world(facing * RUN_SPEED * _pace() * delta))
	var offset := _offset_along_run()
	if not _has_struck and absf(offset.y) <= LANE_WIDTH / 2.0 and offset.x >= -body_radius and offset.x <= HORNS:
		_has_struck = true
		struck_prey.emit()
	if collision == null:
		if _state_seconds >= LONGEST_RUN / RUN_SPEED:
			_enter(State.RECOVERING)
	elif _is_gap(collision):
		edge = -Ground.to_plane(collision.get_normal()).normalized()
		_enter(State.SWAYING)
	else:
		_enter(State.DAZED)
		crashed.emit()


## The prey as the run sees it: x is ahead, y to the side.
func _offset_along_run() -> Vector2:
	return _offset_to_prey().rotated(-facing.angle())


func _enter(state: State) -> void:
	if is_running:
		run_ended.emit()
	_state = state
	_state_seconds = 0.0
	# Neither its friends nor the knight hold it up.
	collision_mask = Room.WALL_LAYER | Room.BROKEN_LAYER if state == State.RUNNING else _own_mask
	match state:
		State.PAWING:
			_has_struck = false
			_threaten(0.0)
			_start_attack()
		State.RUNNING:
			_body.rest_in(CHARGE)
			run_started.emit()
		State.SWAYING, State.DAZED:
			_calm_down()
			_body.rest_in(TEETER)
		_:
			_calm_down()
			_body.rest_in(CharacterModel.IDLE)
