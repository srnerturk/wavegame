class_name StoneWhelp
extends SnowWolf
## A gargoyle cub. It sits like a statue until somebody comes near, and leaps like a wolf. When it misses, its
## head stays in the floor for a while.

signal head_stuck

const WAKES_WITHIN := 6.0
## Nobody has to go and fetch the last one.
const LONGEST_PERCHING_SECONDS := 5.0
const STUCK_SECONDS := 1.6
const STUCK := &"stuck"

var is_stuck: bool:
	get:
		return _is_stuck

var _perching_seconds := randf_range(0.4, 1.0) * LONGEST_PERCHING_SECONDS
var _is_stuck := false


func knock_back(direction: Vector2, distance := KNOCKBACK_DISTANCE, weight := 1.0) -> void:
	_perching_seconds = 0.0
	super(direction, distance, weight)


func _act(delta: float) -> void:
	if _perching_seconds > 0.0:
		_perching_seconds = 0.0 if _offset_to_prey().length() <= WAKES_WITHIN else _perching_seconds - delta
	elif _is_stuck:
		_state_seconds += delta
		if _state_seconds >= STUCK_SECONDS:
			_enter(State.CHASING)
	else:
		super(delta)


func _enter(state: State) -> void:
	super(state)
	_is_stuck = state == State.RECOVERING and not _has_bitten
	if _is_stuck:
		head_stuck.emit()
	_body.rest_in(STUCK if _is_stuck else CharacterModel.IDLE)
