class_name Hearts
extends RefCounted
## The player's life.

enum Outcome { BLOCKED, HURT, DIED }

var current: int:
	get:
		return _current

var maximum: int:
	get:
		return _maximum

var is_full: bool:
	get:
		return _current == _maximum

var _maximum: int
var _current: int
var _has_shield := false


func _init(p_maximum: int) -> void:
	_maximum = p_maximum
	_current = p_maximum


func take_hit() -> Outcome:
	if _has_shield:
		_has_shield = false
		return Outcome.BLOCKED
	_current = maxi(0, _current - 1)
	return Outcome.DIED if _current == 0 else Outcome.HURT


func heal(amount: int) -> void:
	_current = mini(_maximum, _current + amount)


## Takes a full heart along, but never the last one.
func lower_maximum() -> void:
	_maximum -= 1
	_current = maxi(1, _current - 1)


func raise_shield() -> void:
	_has_shield = true
