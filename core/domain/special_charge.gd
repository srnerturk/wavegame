class_name SpecialCharge
extends RefCounted
## Fills up with the enemies slain until the special attack can be released. It is measured in rooms,
## so that it comes equally often in small and in crowded chapters.

const ROOMS_NEEDED := 1.6
## What a dash at the very last moment adds, as a share of the whole.
const DODGE_SHARE := 0.05
## What a slain elite adds for whoever has the cracked crown.
const CROWN_SHARE := 0.15
## Absorbs floating point drift when many small shares are summed.
const TOLERANCE := 0.0001

var is_ready: bool:
	get:
		return _ratio >= 1.0 - TOLERANCE

var ratio: float:
	get:
		return _ratio

var _ratio := 0.0


## The share of a room's enemies that was slain.
func add_rooms(count: float) -> void:
	_add(count / ROOMS_NEEDED)


func add_dodge() -> void:
	_add(DODGE_SHARE)


func add_crown_light() -> void:
	_add(BoonCatalog.CROWN_LIGHT_SHARE)


func add_crown() -> void:
	_add(CROWN_SHARE)


func add_share(share: float) -> void:
	_add(share)


func fill() -> void:
	_ratio = 1.0


func try_spend() -> bool:
	if not is_ready:
		return false
	_ratio = 0.0
	return true


func _add(share: float) -> void:
	_ratio = minf(1.0, _ratio + share)
