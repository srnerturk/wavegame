class_name FireLanesAttack
extends BossAttack
## Both fists tear the floor open, and fire comes out of the cracks.

const LANES := preload("res://game/enemies/boss/fire_lanes.tscn")
const BLOW := &"slam"
const SECONDS := 1.4

var _has_landed := false
var _lanes: FireLanes


func cancel() -> void:
	if is_instance_valid(_lanes) and not _has_landed:
		_lanes.queue_free()


func _begin() -> void:
	_has_landed = false
	_boss.perform(&"slam")
	_lanes = LANES.instantiate()
	_lanes.prey = _boss.prey
	_lanes.lay(Ground.to_plane(_boss.prey.global_position), randf() < 0.5)
	_boss.threat_released.emit(_lanes)
	_boss.blow_prepared.emit(BLOW)


func _proceed(_delta: float) -> bool:
	if not _has_landed and _seconds >= _lanes.warning_seconds:
		_has_landed = true
		_boss.blow_fell.emit(BLOW)
		_boss.ground_shaken.emit(_boss.global_position + Ground.to_world(_boss.facing), 1.5)
	return _seconds >= SECONDS
