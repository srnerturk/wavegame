class_name FireLanesAttack
extends BossAttack
## Both fists tear the floor open, and fire comes out of the cracks.

const LANES := preload("res://game/enemies/boss/fire_lanes.tscn")
const SECONDS := 1.4

var _has_landed := false
var _lanes: FireLanes


func cancel() -> void:
	if is_instance_valid(_lanes) and not _has_landed:
		_lanes.queue_free()


func _begin() -> void:
	_has_landed = false
	_golem.perform(&"slam")
	_lanes = LANES.instantiate()
	_lanes.prey = _golem.prey
	_lanes.lay(Ground.to_plane(_golem.prey.global_position), randf() < 0.5)
	_golem.threat_released.emit(_lanes)


func _proceed(_delta: float) -> bool:
	if not _has_landed and _seconds >= _lanes.warning_seconds:
		_has_landed = true
		_golem.ground_shaken.emit(_golem.global_position + Ground.to_world(_golem.facing), 1.5)
	return _seconds >= SECONDS
