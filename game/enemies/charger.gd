class_name Charger
extends Enemy
## Runs up to its prey, marks the ground around it, then strikes everything inside it.

enum State { CHASING, WINDING_UP, RECOVERING }

@export var attack_range := 1.2
@export var windup_seconds := 0.4
@export var recovery_seconds := 0.6

var _state := State.CHASING
var _state_seconds := 0.0

@onready var _warning: DangerMark = $Warning


func _ready() -> void:
	super()
	_warning.cover_circle(attack_range)
	_warning.hide()


func _act(delta: float) -> void:
	_state_seconds += delta
	match _state:
		State.CHASING:
			if _offset_to_prey().length() <= attack_range:
				_enter(State.WINDING_UP)
			else:
				_approach(delta)
		State.WINDING_UP:
			_warning.progress = _state_seconds / windup_seconds
			if _state_seconds >= windup_seconds:
				_enter(State.RECOVERING)
				if _offset_to_prey().length() <= attack_range:
					struck_prey.emit()
		State.RECOVERING:
			_turn_towards(_offset_to_prey(), delta)
			if _state_seconds >= recovery_seconds:
				_enter(State.CHASING)


func _strikes_within(seconds: float) -> bool:
	return (
		_state == State.WINDING_UP
		and _state_seconds + seconds >= windup_seconds
		and _offset_to_prey().length() <= attack_range
	)


func _enter(state: State) -> void:
	_state = state
	_state_seconds = 0.0
	_warning.visible = state == State.WINDING_UP
	if state == State.WINDING_UP:
		_start_attack()
