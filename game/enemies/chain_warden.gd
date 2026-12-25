class_name ChainWarden
extends RangedEnemy
## Swings an anchor over his head and throws it. Whoever it catches is dragged to his fists. A column stops
## the anchor, a dash slips out of the chain, and while the anchor lies about he can be thrown himself.

signal anchor_thrown
signal prey_caught
## The anchor lies in the floor or in a wall.
signal anchor_stuck
## The prey is at his feet, and a blow follows.
signal fists_raised

enum State { KEEPING_DISTANCE, SWINGING, THROWING, HAULING, WINDING_UP, DISARMED }

const ANCHOR := preload("res://content/models/anchor.glb")
const SWING_SECONDS := 0.9
## After this the anchor goes where he looks.
const AIMING_SECONDS := 0.6
const ANCHOR_SPEED := 15.0
const CHAIN_LENGTH := 9.0
const CATCHES_WITHIN := 0.75
const HAUL_SPEED := 9.0
const LONGEST_HAUL_SECONDS := 1.3
const HAULED_TO := 1.6
const BLOW_SECONDS := 0.6
const BLOW_REACH := 2.1
const DISARMED_SECONDS := 1.8
const REST_SECONDS := 1.0
const HAUL := &"haul"

var is_disarmed: bool:
	get:
		return _state == State.DISARMED

var _state := State.KEEPING_DISTANCE
var _state_seconds := 0.0
var _anchor_way := 0.0
## Null while the anchor is in his hand.
var _chain: AnchorChain


func _ready() -> void:
	super()
	_body.hold(ANCHOR)


## Too heavy as long as the anchor holds him.
func throw_back(direction: Vector2) -> void:
	if is_disarmed:
		_enter(State.KEEPING_DISTANCE)
		super(direction)


func reel_in(center: Vector2) -> void:
	if is_disarmed:
		_enter(State.KEEPING_DISTANCE)
		super(center)


func _act(delta: float) -> void:
	_state_seconds += delta
	match _state:
		State.KEEPING_DISTANCE:
			if _take_position(delta) and _state_seconds >= REST_SECONDS:
				_enter(State.SWINGING)
		State.SWINGING:
			_threaten(_state_seconds / SWING_SECONDS)
			if _state_seconds <= AIMING_SECONDS:
				_turn_towards(_offset_to_prey(), delta)
			if _state_seconds >= SWING_SECONDS:
				_enter(State.THROWING)
		State.THROWING:
			_throw_on(delta)
		State.HAULING:
			_haul(delta)
		State.WINDING_UP:
			_threaten(_state_seconds / BLOW_SECONDS)
			if _state_seconds >= BLOW_SECONDS:
				_enter(State.KEEPING_DISTANCE)
				if _offset_to_prey().length() <= BLOW_REACH:
					struck_prey.emit()
		State.DISARMED:
			if _state_seconds >= DISARMED_SECONDS:
				_enter(State.KEEPING_DISTANCE)


func _strikes_within(seconds: float) -> bool:
	return (
		_state == State.WINDING_UP
		and _state_seconds + seconds >= BLOW_SECONDS
		and _offset_to_prey().length() <= BLOW_REACH
	)


func _throw_on(delta: float) -> void:
	var step := ANCHOR_SPEED * delta
	var wall := _wall_ahead(_anchor_way + step)
	_anchor_way = minf(minf(_anchor_way + step, wall), CHAIN_LENGTH)
	_show_anchor(Ground.to_plane(global_position) + facing * _anchor_way)
	var anchor := facing * _anchor_way
	if anchor.distance_to(_offset_to_prey()) <= CATCHES_WITHIN and _drag(Vector2.ZERO):
		prey_caught.emit()
		_enter(State.HAULING)
	elif _anchor_way >= minf(wall, CHAIN_LENGTH):
		_enter(State.DISARMED)


func _haul(delta: float) -> void:
	var offset := _offset_to_prey()
	facing = offset.normalized()
	if not _drag(-facing * HAUL_SPEED * delta) or not _is_way_clear() or _state_seconds >= LONGEST_HAUL_SECONDS:
		_enter(State.DISARMED)
		return
	_show_anchor(Ground.to_plane(prey.global_position))
	if offset.length() <= HAULED_TO:
		_enter(State.WINDING_UP)


## Returns whether the prey is held.
func _drag(step: Vector2) -> bool:
	return prey is Player and (prey as Player).drag_along(step)


func _wall_ahead(farthest: float) -> float:
	var from := Ground.to_world(Ground.to_plane(global_position), EYE_HEIGHT)
	var query := PhysicsRayQueryParameters3D.create(
		from, from + Ground.to_world(facing * farthest), Room.WALL_LAYER)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return INF if hit.is_empty() else from.distance_to(hit.position)


func _show_anchor(place: Vector2) -> void:
	_chain.reach(_body.hand_place(CharacterModel.RIGHT_HAND), relief.on_ground(place), is_disarmed)


func _enter(state: State) -> void:
	_state = state
	_state_seconds = 0.0
	match state:
		State.SWINGING:
			_threaten(0.0)
			_start_attack()
		State.THROWING:
			_anchor_way = 0.0
			_calm_down()
			_body.drop(CharacterModel.RIGHT_HAND)
			_chain = AnchorChain.new()
			add_child(_chain)
			_show_anchor(Ground.to_plane(global_position))
			anchor_thrown.emit()
		State.HAULING:
			_body.play(HAUL)
		State.WINDING_UP:
			_threaten(0.0)
			_take_anchor_back()
			_body.play(HAUL)
			fists_raised.emit()
		State.DISARMED:
			_calm_down()
			_show_anchor(Ground.to_plane(global_position) + facing * _anchor_way)
			anchor_stuck.emit()
		State.KEEPING_DISTANCE:
			_calm_down()
			_take_anchor_back()


func _take_anchor_back() -> void:
	if _chain:
		_chain.queue_free()
		_chain = null
		_body.hold(ANCHOR)
