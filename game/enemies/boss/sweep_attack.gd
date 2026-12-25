class_name SweepAttack
extends BossAttack
## One or more blows with its own body. It reddens, steps after its prey and strikes everything before it.

@export var blow := &"king_cut"
## By stage.
@export var blows: Array[int] = [1, 2, 3]
@export var first_windup := 0.8
@export var next_windup := 0.55
## They take turns.
@export var clips: Array[StringName] = [&"slash_1", &"slash_2"]
## The moment of each clip at which it lands.
@export var lands_at: Array[float] = [0.45, 0.4]
@export var reach := 2.8
@export var half_angle_degrees := 65.0
@export var longest_step := 2.2
@export var recovery_seconds := 0.5

const STANDS_OFF := 1.4

var _blow := 0
var _way := Vector2.ZERO
var _has_swung := false


func cancel() -> void:
	_boss.calm_down()


func strikes_within(time: float) -> bool:
	return _blow < _count() and _seconds + time >= _windup() and _reaches_prey()


func _is_in_place() -> bool:
	return _boss.offset_to_prey().length() <= reach + longest_step * 0.6


func _begin() -> void:
	_blow = 0
	_aim()


func _proceed(_delta: float) -> bool:
	if _blow == _count():
		return _seconds >= recovery_seconds
	_boss.threaten(_seconds / _windup())
	if not _has_swung and _seconds >= _windup() - lands_at[_blow % lands_at.size()]:
		_has_swung = true
		_boss.perform(clips[_blow % clips.size()])
	_boss.velocity = Ground.to_world(_way / _windup())
	_boss.move_and_slide()
	if _seconds >= _windup():
		_land()
	return false


func _count() -> int:
	return blows[_boss.stage - 1]


func _windup() -> float:
	return first_windup if _blow == 0 else next_windup


func _aim() -> void:
	var offset := _boss.offset_to_prey()
	if offset.length() > 0.1:
		_boss.facing = offset.normalized()
	_way = _boss.facing * clampf(offset.length() - STANDS_OFF, 0.0, longest_step)
	_seconds = 0.0
	_has_swung = false
	_boss.threaten(0.0)
	_boss.blow_prepared.emit(blow)


func _land() -> void:
	_boss.calm_down()
	_boss.blow_fell.emit(blow)
	if _reaches_prey():
		_boss.struck_prey.emit()
	_blow += 1
	_seconds = 0.0
	if _blow < _count():
		_aim()


func _reaches_prey() -> bool:
	var offset := _boss.offset_to_prey()
	return (
		offset.length() <= _boss.body_radius
		or (offset.length() <= reach and absf(_boss.facing.angle_to(offset)) <= deg_to_rad(half_angle_degrees))
	)
