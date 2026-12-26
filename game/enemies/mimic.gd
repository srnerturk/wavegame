class_name Mimic
extends Charger
## Stands behind a hard door as if it were a chest. Now and then it cannot help breathing.

signal woke

const WAKING_DISTANCE := 1.9
const WAKE_SECONDS := 0.6
const BREATH_PAUSE := 3.5
const BREATHE := &"breathe"
const WAKE := &"wake"
## How it stands from then on. Before, it is as still as a chest.
const AWAKE := &"awake"

var is_asleep := true

var _waking_seconds := 0.0
var _seconds_until_breath := BREATH_PAUSE


func _ready() -> void:
	super()
	# A chest does not come out of the floor.
	_emerging_seconds = EMERGE_SECONDS
	_body.scale = Vector3.ONE
	_portal.hide()


func knock_back(direction: Vector2, distance := KNOCKBACK_DISTANCE, weight := 1.0) -> void:
	_wake()
	super(direction, distance, weight)


func pull_towards(center: Vector2, nearest_distance: float, step: float) -> void:
	_wake()
	super(center, nearest_distance, step)


func _act(delta: float) -> void:
	if is_asleep:
		_sleep(delta)
	elif _waking_seconds < WAKE_SECONDS:
		_waking_seconds += delta
	else:
		super(delta)


func _sleep(delta: float) -> void:
	facing = Vector2.DOWN
	if _offset_to_prey().length() <= WAKING_DISTANCE:
		_wake()
		return
	_seconds_until_breath -= delta
	if _seconds_until_breath <= 0.0:
		_seconds_until_breath = BREATH_PAUSE
		_body.play(BREATHE)


func _wake() -> void:
	if is_asleep:
		is_asleep = false
		_body.rest_in(AWAKE)
		_body.play(WAKE)
		woke.emit()
