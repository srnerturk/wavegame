class_name Charger
extends Enemy
## Runs up to its prey, warns with a ring, then strikes everything inside it.

enum State { CHASING, WINDING_UP, RECOVERING }

@export var attack_range := 1.2
@export var windup_seconds := 0.4
@export var recovery_seconds := 0.6

var _state := State.CHASING
var _state_seconds := 0.0

@onready var _warning: Node3D = $Warning


func _ready() -> void:
	super()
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
			_warning.scale = Vector3.ONE * attack_range * lerpf(0.3, 1.0, minf(_state_seconds / windup_seconds, 1.0))
			if _state_seconds >= windup_seconds:
				_enter(State.RECOVERING)
				if _offset_to_prey().length() <= attack_range:
					struck_prey.emit()
		State.RECOVERING:
			_turn_towards(_offset_to_prey(), delta)
			if _state_seconds >= recovery_seconds:
				_enter(State.CHASING)


func _enter(state: State) -> void:
	_state = state
	_state_seconds = 0.0
	_warning.visible = state == State.WINDING_UP
	if state == State.WINDING_UP:
		_body.play(ATTACK)
