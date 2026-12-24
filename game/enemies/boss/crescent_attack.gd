class_name CrescentAttack
extends BossAttack
## A great sweep that sends three blades of ice across the yard. There is room between them.

const CRESCENT := preload("res://game/enemies/boss/ice_crescent.tscn")
const COUNT := 3
const SPREAD := deg_to_rad(28.0)
const WINDUP_SECONDS := 0.7
const SECONDS := 1.2
const LENGTH := 13.0
const WIDTH := 1.1
const NEAREST_PREY := 3.0

var _has_released := false
var _marks: Array[DangerMark] = []


func _ready() -> void:
	for i in COUNT:
		var mark := DangerMark.new()
		mark.shape = FloorSeal.Shape.LANE
		mark.top_level = true
		mark.hide()
		add_child(mark)
		_marks.append(mark)


func cancel() -> void:
	for mark in _marks:
		mark.hide()


func _is_in_place() -> bool:
	return _boss.offset_to_prey().length() >= NEAREST_PREY


func _begin() -> void:
	_has_released = false
	_boss.facing = _boss.offset_to_prey().normalized()
	for i in COUNT:
		var direction := _direction_of(i)
		var length := _boss.distance_to_wall(direction, LENGTH)
		_marks[i].size = Vector2(length, WIDTH)
		_marks[i].global_position = _boss.global_position + Ground.to_world(
			direction * length / 2.0, DangerMark.HEIGHT)
		_marks[i].global_rotation.y = -direction.angle()
		_marks[i].show()
	_boss.perform(&"crescent")


func _proceed(_delta: float) -> bool:
	for mark in _marks:
		mark.progress = _seconds / WINDUP_SECONDS
	if _seconds >= WINDUP_SECONDS and not _has_released:
		_has_released = true
		cancel()
		for i in COUNT:
			_release(_direction_of(i))
	return _seconds >= SECONDS


func _direction_of(index: int) -> Vector2:
	return _boss.facing.rotated((index - (COUNT - 1) / 2.0) * SPREAD)


func _release(direction: Vector2) -> void:
	var crescent: IceCrescent = CRESCENT.instantiate()
	crescent.direction = direction
	crescent.prey = _boss.prey
	crescent.position = _boss.global_position + Ground.to_world(direction * _boss.body_radius)
	_boss.threat_released.emit(crescent)
