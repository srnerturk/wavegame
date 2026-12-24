class_name SpecialCharge
extends RefCounted
## Fills up with kills until the special attack can be released.

const KILLS_NEEDED := 25

var is_ready: bool:
	get:
		return _kills == KILLS_NEEDED

var ratio: float:
	get:
		return float(_kills) / KILLS_NEEDED

var _kills := 0


func add_kills(count: int) -> void:
	_kills = mini(KILLS_NEEDED, _kills + count)


func try_spend() -> bool:
	if not is_ready:
		return false
	_kills = 0
	return true
