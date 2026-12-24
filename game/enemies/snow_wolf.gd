class_name SnowWolf
extends Enemy
## Crouches, then leaps along a marked lane and bites whoever is still in it.
## From higher ground it does not look for the stairs: it jumps down.

signal leapt

enum State { CHASING, CROUCHING, LEAPING, RECOVERING, JUMPING_DOWN }

const LEAP_FROM := 3.2
const CROUCH_SECONDS := 0.45
const LEAP_SECONDS := 0.3
const LEAP_LENGTH := 4.0
const LEAP_SPEED := LEAP_LENGTH / LEAP_SECONDS
const LEAP_HEIGHT := 0.35
const LANE_WIDTH := 1.0
const RECOVERY_SECONDS := 0.8
const JUMP_SECONDS := 0.4
const JUMP_SPEED := 9.0
## Stairs never fall this much within one stride, only edges do.
const DROP := 0.5
const LOOK_AHEAD := 1.2
const EYE_HEIGHT := 0.6

var _state := State.CHASING
var _state_seconds := 0.0
var _has_bitten := false
var _takeoff_height := 0.0
var _landing_height := 0.0

@onready var _own_mask := collision_mask
@onready var _warning: DangerMark = $Body/Warning


func _ready() -> void:
	super()
	var length := LEAP_LENGTH + body_radius
	_warning.shape = FloorSeal.Shape.LANE
	_warning.size = Vector2(length, LANE_WIDTH)
	_warning.position = Vector3(length / 2.0, DangerMark.HEIGHT, 0.0)
	_warning.hide()


func _act(delta: float) -> void:
	_state_seconds += delta
	match _state:
		State.CHASING:
			_chase(delta)
		State.CROUCHING:
			_warning.progress = _state_seconds / CROUCH_SECONDS
			if _state_seconds >= CROUCH_SECONDS:
				_take_off(State.LEAPING, LEAP_LENGTH)
		State.LEAPING:
			_fly(LEAP_SPEED, LEAP_SECONDS)
			_bite()
			if _state_seconds >= LEAP_SECONDS:
				_enter(State.RECOVERING)
		State.JUMPING_DOWN:
			_fly(JUMP_SPEED, JUMP_SECONDS)
			if _state_seconds >= JUMP_SECONDS:
				_enter(State.CHASING)
		State.RECOVERING:
			_turn_towards(_offset_to_prey(), delta)
			if _state_seconds >= RECOVERY_SECONDS:
				_enter(State.CHASING)


func _strikes_within(seconds: float) -> bool:
	var seconds_to_takeoff := 0.0
	match _state:
		State.CROUCHING:
			seconds_to_takeoff = CROUCH_SECONDS - _state_seconds
		State.LEAPING:
			if _has_bitten:
				return false
		_:
			return false
	var offset := _offset_along_leap()
	return (
		absf(offset.y) <= LANE_WIDTH / 2.0
		and offset.x >= 0.0 and offset.x <= LEAP_LENGTH + body_radius
		and seconds_to_takeoff + offset.x / LEAP_SPEED <= seconds
	)


func _chase(delta: float) -> void:
	if _offset_to_prey().length() <= LEAP_FROM and _is_way_clear():
		facing = _offset_to_prey().normalized()
		_enter(State.CROUCHING)
	elif relief.height_at(Ground.to_plane(prey.global_position)) < global_position.y - DROP:
		_run_for_the_edge(delta)
	else:
		_approach(delta)


func _run_for_the_edge(delta: float) -> void:
	var heading := _offset_to_prey().normalized()
	_turn_towards(heading, delta)
	if _height_ahead(LOOK_AHEAD) < global_position.y - DROP:
		collision_mask = _own_mask & ~Room.EDGE_LAYER
		_take_off(State.JUMPING_DOWN, JUMP_SPEED * JUMP_SECONDS)
		return
	if _is_blocked:
		heading = heading.rotated(deg_to_rad(DETOUR_DEGREES) * _detour_side)
	_walk(heading)
	_is_blocked = get_real_velocity().length() < velocity.length() * BLOCKED_SPEED_SHARE


func _take_off(state: State, length: float) -> void:
	_takeoff_height = global_position.y
	_landing_height = _height_ahead(length)
	_enter(state)
	leapt.emit()


## The body follows a curve of its own, whatever the ground below it does.
func _fly(flight_speed: float, seconds: float) -> void:
	_drift = Vector2.ZERO
	velocity = Ground.to_world(facing * flight_speed)
	move_and_slide()
	var share := minf(1.0, _state_seconds / seconds)
	var height := lerpf(_takeoff_height, _landing_height, share * share)
	_body.position.y = height + LEAP_HEIGHT * sin(PI * share) - global_position.y


func _bite() -> void:
	var offset := _offset_along_leap()
	if _has_bitten or absf(offset.y) > LANE_WIDTH / 2.0 or absf(offset.x) > body_radius:
		return
	_has_bitten = true
	struck_prey.emit()


func _enter(state: State) -> void:
	_state = state
	_state_seconds = 0.0
	_warning.visible = state == State.CROUCHING
	if state == State.CROUCHING:
		_has_bitten = false
		_start_attack()
	elif state in [State.CHASING, State.RECOVERING]:
		_body.position.y = 0.0
		collision_mask = _own_mask


func _height_ahead(distance: float) -> float:
	return relief.height_at(Ground.to_plane(global_position) + facing * distance)


## The prey as the leap sees it: x is ahead, y to the side.
func _offset_along_leap() -> Vector2:
	return _offset_to_prey().rotated(-facing.angle())


## Neither a wall nor the edge of a terrace lies in between. Both stand on the plane.
func _is_way_clear() -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		Ground.to_world(Ground.to_plane(global_position), EYE_HEIGHT),
		Ground.to_world(Ground.to_plane(prey.global_position), EYE_HEIGHT),
		Room.WALL_LAYER | Room.EDGE_LAYER
	)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()
