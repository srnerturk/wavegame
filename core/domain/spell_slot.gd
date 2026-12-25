class_name SpellSlot
extends RefCounted
## The one spell the player carries, and the time it needs to return.

## Null until one is learned.
var spell: Spell:
	get:
		return _spell

var is_ready: bool:
	get:
		return _spell != null and _cooldown.is_ready

var ratio: float:
	get:
		return _cooldown.ratio

var _spell: Spell
var _cooldown := Cooldown.new(Spell.COOLDOWN_SECONDS)


func learn(new_spell: Spell) -> void:
	_spell = new_spell
	_cooldown = Cooldown.new(Spell.COOLDOWN_SECONDS)


func try_spend() -> bool:
	return is_ready and _cooldown.try_spend()


func tick(delta: float) -> void:
	_cooldown.tick(delta)
