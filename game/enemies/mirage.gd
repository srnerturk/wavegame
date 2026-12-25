class_name Mirage
extends Enemy
## Comes alone and splits into three before the eyes of its prey. They circle it far from each other, so that
## a blow can pick one of them. Now and then one darts in: the real one strikes, an image only pulls back again.

## Where its images rise. It has already moved to a place of its own.
signal split(places: Array[Vector3])

enum State { COMING, GATHERING, CIRCLING, DARTING, WINDING_UP, RECOVERING, STAGGERED }

const SPLIT_DISTANCE := 6.0
## It stands still that long, so that everybody sees it split.
const GATHER_SECONDS := 0.8
const STAGGER_SECONDS := 2.0
const STAGGER_TINT := Color(1.0, 0.86, 0.5, 0.4)
const CIRCLE_RADIUS := 3.6
## The one who split and those who came out of it.
const FAMILY := &"mirage_family"
## Share of its speed at which it circles while the gaps on both sides are even.
const STROLL := 0.45
## How firmly it moves on into the wider gap.
const SPREAD_PULL := 2.0
## How firmly it returns to its circle.
const CIRCLE_PULL := 0.9
const SHORTEST_PATIENCE := 0.7
const LONGEST_PATIENCE := 1.7

## How many come out of one, itself included.
@export var count := 3
@export var attack_range := 1.25
@export var windup_seconds := 0.5
@export var recovery_seconds := 0.6

var is_staggered: bool:
	get:
		return _state == State.STAGGERED
## On its way to its prey, or striking it.
var is_striking_out: bool:
	get:
		return _state in [State.DARTING, State.WINDING_UP]
## Only an image can be.
var is_seen_through := false:
	set(value):
		if value != is_seen_through:
			is_seen_through = value
			_body.turn_hollow(value)

var _state := State.COMING
var _state_seconds := 0.0
var _patience := randf_range(SHORTEST_PATIENCE, LONGEST_PATIENCE)
## All go the same way round, unless something stands in the way.
var _way_round := 1.0

@onready var _warning: DangerMark = $Warning


func _ready() -> void:
	super()
	add_to_group(FAMILY)
	_warning.cover_circle(attack_range)
	_warning.hide()


func make_elite() -> void:
	super()
	count += 1


func become_image() -> void:
	super()
	_enter(State.CIRCLING)


## It was found among its images.
func stagger() -> void:
	_enter(State.STAGGERED)
	_set_tint(STAGGER_TINT)


## It was struck instead of the real one, and has become as real as that.
func awaken() -> void:
	is_seen_through = false
	is_image = false
	remove_from_group(IMAGES)
	_body.show_reflection(true)
	_body.flash()
	_enter(State.CIRCLING)


func _act(delta: float) -> void:
	_state_seconds += delta
	match _state:
		State.COMING:
			if _offset_to_prey().length() <= SPLIT_DISTANCE:
				_enter(State.GATHERING)
			else:
				_approach(delta)
		State.GATHERING:
			_turn_towards(_offset_to_prey(), delta)
			if _state_seconds >= GATHER_SECONDS:
				_split()
		State.CIRCLING:
			_circle(delta)
			if _state_seconds >= _patience and _is_its_turn():
				_enter(State.DARTING)
		State.DARTING:
			if _offset_to_prey().length() <= attack_range:
				_enter(State.CIRCLING if is_image else State.WINDING_UP)
			else:
				_approach(delta)
		State.WINDING_UP:
			_warning.progress = _state_seconds / windup_seconds
			if _state_seconds >= windup_seconds:
				_enter(State.RECOVERING)
				if _offset_to_prey().length() <= attack_range:
					struck_prey.emit()
		State.RECOVERING:
			if _state_seconds >= recovery_seconds:
				_enter(State.CIRCLING)
		State.STAGGERED:
			if _state_seconds >= STAGGER_SECONDS:
				_clear_tint()
				_enter(State.GATHERING)


func _strikes_within(seconds: float) -> bool:
	return (
		_state == State.WINDING_UP
		and _state_seconds + seconds >= windup_seconds
		and _offset_to_prey().length() <= attack_range
	)


## Waits as long as there is no room for all.
func _split() -> void:
	var places := SplitPlaces.find(self, count)
	if places.is_empty():
		return
	places.shuffle()
	global_position = places.pop_back()
	# All rise at once, or everybody would know which one was there before.
	_emerging_seconds = 0.0
	_body.scale = Vector3.ONE * 0.01
	_enter(State.CIRCLING)
	split.emit(places)


func _circle(delta: float) -> void:
	var offset := _offset_to_prey()
	if offset.length() > CIRCLE_RADIUS * 1.5:
		_approach(delta)
		return
	var inward := offset.normalized()
	var too_far := (offset.length() - CIRCLE_RADIUS) * CIRCLE_PULL
	_turn_towards(offset, delta)
	var around := clampf(STROLL * _way_round + _pull_of_wider_gap(), -1.0, 1.0)
	_walk((inward.orthogonal() * around + inward * too_far).limit_length())
	if get_real_velocity().length() < velocity.length() * BLOCKED_SPEED_SHARE:
		_way_round = -_way_round


## Positive if there is more room ahead, on the way round, than behind.
func _pull_of_wider_gap() -> float:
	var ahead := TAU
	var behind := TAU
	for one in _family():
		var gap := fposmod(_offset_to_prey().angle_to(Ground.to_plane(prey.global_position - one.global_position)), TAU)
		ahead = minf(ahead, gap)
		behind = minf(behind, TAU - gap)
	return (ahead - behind) / TAU * SPREAD_PULL


## As long as one has to be told from the others, they come one by one.
func _is_its_turn() -> bool:
	if get_tree().get_nodes_in_group(IMAGES).is_empty():
		return true
	return not _family().any(func(one: Node3D) -> bool: return one is Mirage and one.is_striking_out)


func _family() -> Array[Node]:
	return get_tree().get_nodes_in_group(FAMILY).filter(func(one: Node) -> bool: return one != self)


func _enter(state: State) -> void:
	_state = state
	_state_seconds = 0.0
	_warning.visible = state == State.WINDING_UP
	match state:
		State.CIRCLING:
			_patience = randf_range(SHORTEST_PATIENCE, LONGEST_PATIENCE)
			_way_round = 1.0
		State.WINDING_UP:
			_start_attack()
