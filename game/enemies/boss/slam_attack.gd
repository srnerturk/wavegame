class_name SlamAttack
extends BossAttack
## The boss brings its weapon down with both hands on a marked circle.

## It has come down, whether it strikes or not.
signal landed

const BLOW := &"king_slam"
const RADIUS := 2.4
const AHEAD := 2.7
const LANDS_AT := 0.7
const RECOVERY_SECONDS := 0.7
const FARTHEST_PREY := AHEAD + RADIUS
const SLAM := &"slam"

@export var blow := BLOW
@export var windup_seconds := 1.1

var _center := Vector2.ZERO
var _has_swung := false
var _has_landed := false

@onready var _warning: DangerMark = $Warning


func _ready() -> void:
	_warning.top_level = true
	_warning.cover_circle(RADIUS)
	_warning.hide()


func cancel() -> void:
	_warning.hide()
	_boss.calm_down()


func strikes_within(time: float) -> bool:
	return not _has_landed and _seconds + time >= windup_seconds and _reaches_prey()


func _is_in_place() -> bool:
	return _boss.offset_to_prey().length() <= FARTHEST_PREY


func _begin() -> void:
	_has_swung = false
	_has_landed = false
	_center = Ground.to_plane(_boss.global_position) + _boss.facing * AHEAD
	_warning.global_position = Ground.to_world(_center, DangerMark.HEIGHT)
	_warning.progress = 0.0
	_warning.show()
	_boss.blow_prepared.emit(blow)


func _proceed(_delta: float) -> bool:
	if _has_landed:
		return _seconds >= windup_seconds + RECOVERY_SECONDS
	_warning.progress = _seconds / windup_seconds
	_boss.threaten(_seconds / windup_seconds)
	if not _has_swung and _seconds >= windup_seconds - LANDS_AT:
		_has_swung = true
		_boss.perform(SLAM)
	if _seconds >= windup_seconds:
		_land()
	return false


func _land() -> void:
	_has_landed = true
	cancel()
	_boss.blow_fell.emit(blow)
	_boss.ground_shaken.emit(Ground.to_world(_center), RADIUS)
	landed.emit()
	if _reaches_prey():
		_boss.struck_prey.emit()


func _reaches_prey() -> bool:
	return Ground.to_plane(_boss.prey.global_position).distance_to(_center) <= RADIUS
