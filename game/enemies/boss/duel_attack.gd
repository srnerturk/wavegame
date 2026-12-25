class_name DuelAttack
extends BossAttack
## A string of cuts. He steps after his prey, and each cut shows where it lands before it does.

const BLOW := &"cut"
const RADIUS := 1.6
const AHEAD := 1.3
const FIRST_WINDUP := 0.55
const NEXT_WINDUP := 0.5
const RECOVERY_SECONDS := 0.45
const LONGEST_STEP := 2.6
const FARTHEST_PREY := AHEAD + LONGEST_STEP
## The moment of the clip at which the blade lands, so that it begins just that long before.
const CLIPS: Array[StringName] = [&"cut_right", &"cut_left"]
const LANDS_AT: Array[float] = [0.55, 0.35]

## By stage.
@export var cuts: Array[int] = [2, 3, 3]
@export var first_windup := FIRST_WINDUP
@export var next_windup := NEXT_WINDUP
@export var clips := CLIPS
@export var lands_at := LANDS_AT

var _center := Vector2.ZERO
var _cut := 0
var _way := Vector2.ZERO
var _has_swung := false

@onready var _warning: DangerMark = $Warning


func _ready() -> void:
	_warning.top_level = true
	_warning.cover_circle(RADIUS)
	_warning.hide()


func cancel() -> void:
	_warning.hide()


func strikes_within(time: float) -> bool:
	return _cut < cuts[_boss.stage - 1] and _seconds + time >= _windup() and _reaches_prey()


func _is_in_place() -> bool:
	return _boss.offset_to_prey().length() <= FARTHEST_PREY


func _begin() -> void:
	_cut = 0
	_aim()


func _proceed(delta: float) -> bool:
	if _cut == cuts[_boss.stage - 1]:
		return _seconds >= RECOVERY_SECONDS
	_warning.progress = _seconds / _windup()
	if not _has_swung and _seconds >= _windup() - lands_at[_cut % 2]:
		_has_swung = true
		_boss.perform(clips[_cut % 2])
	_boss.velocity = Ground.to_world(_way / _windup())
	_boss.move_and_slide()
	if _seconds >= _windup():
		_land()
	return false


func _windup() -> float:
	return first_windup if _cut == 0 else next_windup


func _aim() -> void:
	var offset := _boss.offset_to_prey()
	_boss.facing = offset.normalized() if offset.length() > 0.1 else _boss.facing
	_way = _boss.facing * clampf(offset.length() - AHEAD, 0.0, LONGEST_STEP)
	_center = Ground.to_plane(_boss.global_position) + _way + _boss.facing * AHEAD
	_warning.global_position = Ground.to_world(_center, DangerMark.HEIGHT)
	_warning.progress = 0.0
	_warning.show()
	_seconds = 0.0
	_has_swung = false


func _land() -> void:
	_warning.hide()
	_boss.blow_fell.emit(BLOW)
	if _reaches_prey():
		_boss.struck_prey.emit()
	_cut += 1
	_seconds = 0.0
	if _cut < cuts[_boss.stage - 1]:
		_aim()


func _reaches_prey() -> bool:
	return Ground.to_plane(_boss.prey.global_position).distance_to(_center) <= RADIUS
