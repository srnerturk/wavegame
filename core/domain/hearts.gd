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

## The last one that is lost brings all of them back.
var return_when_lost := false

var _maximum: int
var _current: int
var _has_shield := false


func _init(p_maximum: int) -> void:
	_maximum = p_maximum
	_current = p_maximum


## A shield stops the whole hit, however heavy.
func take_hit(hearts: int = 1) -> Outcome:
	if _has_shield:
		_has_shield = false
		return Outcome.BLOCKED
	_current = maxi(0, _current - hearts)
	if _current == 0 and return_when_lost:
		_current = _maximum
	return Outcome.DIED if _current == 0 else Outcome.HURT


func heal(amount: int) -> void:
	_current = mini(_maximum, _current + amount)


## The new one comes full.
func raise_maximum() -> void:
	_maximum += 1
	_current += 1


## Takes a full heart along, but never the last one.
func lower_maximum() -> void:
	_maximum -= 1
	_current = maxi(1, _current - 1)


func raise_shield() -> void:
	_has_shield = true
