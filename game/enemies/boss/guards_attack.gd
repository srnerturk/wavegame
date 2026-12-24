class_name GuardsAttack
extends BossAttack
## A roar that brings runners out of the floor.

const CALL_SECONDS := 0.4
const SECONDS := 1.0

var _has_called := false


func _begin() -> void:
	_has_called = false
	_golem.perform(&"roar")


func _proceed(_delta: float) -> bool:
	if _seconds >= CALL_SECONDS and not _has_called:
		_has_called = true
		_golem.guards_called.emit()
	return _seconds >= SECONDS
