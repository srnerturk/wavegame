class_name SpellSlot
extends RefCounted
## The one spell the player carries, and the time it needs to return.

## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

## Null until one is learned.
var spell: Spell:
	get:
		return _spell

var is_ready: bool:
	get:
		return _spell != null and _seconds_left <= TIME_TOLERANCE

var ratio: float:
	get:
		return 1.0 - _seconds_left / Spell.COOLDOWN_SECONDS

var _spell: Spell
var _seconds_left := 0.0


func learn(new_spell: Spell) -> void:
	_spell = new_spell
	_seconds_left = 0.0


func try_spend() -> bool:
	if not is_ready:
		return false
	_seconds_left = Spell.COOLDOWN_SECONDS
	return true


func tick(delta: float) -> void:
	_seconds_left = maxf(0.0, _seconds_left - delta)
