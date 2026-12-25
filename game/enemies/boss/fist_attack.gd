class_name FistAttack
extends BossAttack
## A fist that crushes everything in a circle in front of the golem.

const BLOW := &"fist"
const RADIUS := 2.2
const AHEAD := 1.9
const WINDUP_SECONDS := 0.8
const SECONDS := 1.5
const FARTHEST_PREY := AHEAD + RADIUS * 0.8

var _center := Vector2.ZERO
var _has_landed := false

@onready var _warning: DangerMark = $Warning


func _ready() -> void:
	_warning.top_level = true
	_warning.cover_circle(RADIUS)
	_warning.hide()


func cancel() -> void:
	_warning.hide()


func strikes_within(time: float) -> bool:
	return not _has_landed and _seconds + time >= WINDUP_SECONDS and _reaches_prey()


func _is_in_place() -> bool:
	return _boss.offset_to_prey().length() <= FARTHEST_PREY


func _begin() -> void:
	_has_landed = false
	_center = Ground.to_plane(_boss.global_position) + _boss.facing * AHEAD
	_warning.global_position = Ground.to_world(_center, DangerMark.HEIGHT)
	_warning.show()
	_boss.perform(&"attack")
	_boss.blow_prepared.emit(BLOW)


func _proceed(_delta: float) -> bool:
	_warning.progress = _seconds / WINDUP_SECONDS
	if _seconds >= WINDUP_SECONDS and not _has_landed:
		_land()
	return _seconds >= SECONDS


func _land() -> void:
	_has_landed = true
	_warning.hide()
	_boss.blow_fell.emit(BLOW)
	_boss.ground_shaken.emit(Ground.to_world(_center), RADIUS)
	if _reaches_prey():
		_boss.prey_crushed.emit()


func _reaches_prey() -> bool:
	return Ground.to_plane(_boss.prey.global_position).distance_to(_center) <= RADIUS
