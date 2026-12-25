class_name GolemFireBar
extends Node3D
## Two arms of fire that turn around the golem for as long as it lives.

signal struck_prey
signal ignited
signal died_down

const REACH := 4.2
const HALF_WIDTH := 0.4
const WARNING_SECONDS := 1.0
const SECONDS_PER_TURN := 4.5

var prey: Node3D
var is_burning := false

var _warning_seconds := 0.0

@onready var _warning: DangerMark = $Warning
@onready var _arm: Node3D = $Arm


func _ready() -> void:
	_warning.shape = FloorSeal.Shape.SQUARE
	_warning.size = Vector2(REACH, HALF_WIDTH) * 2.0
	put_out()


func light_up() -> void:
	_warning_seconds = 0.0
	_warning.show()
	set_physics_process(true)


func put_out() -> void:
	is_burning = false
	_warning.hide()
	_arm.hide()
	set_physics_process(false)
	died_down.emit()


## Takes a place on the ground plane as the turning bar sees it.
func covers(place: Vector2) -> bool:
	return absf(place.x) <= REACH and absf(place.y) <= HALF_WIDTH


func _physics_process(delta: float) -> void:
	if not is_burning:
		_warning_seconds += delta
		_warning.progress = _warning_seconds / WARNING_SECONDS
		if _warning_seconds >= WARNING_SECONDS:
			_ignite()
		return
	rotate_y(TAU / SECONDS_PER_TURN * delta)
	if covers(Ground.to_plane(to_local(prey.global_position))):
		struck_prey.emit()


func _ignite() -> void:
	is_burning = true
	_warning.hide()
	_arm.show()
	ignited.emit()
