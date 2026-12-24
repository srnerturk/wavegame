class_name Spell
extends RefCounted
## Something the player casts beside the sword. It does no damage by itself: what it touches
## freezes or burns.

const ICE_WAVE := &"ice_wave"
const FLAME_WAVE := &"flame_wave"
const COOLDOWN_SECONDS := 12.0

var id: StringName
## Whom it reaches. Only the shape counts, not the damage.
var area: Beam

static var _spells: Array[Spell] = [
	Spell.new(ICE_WAVE, BurstBeam.new(5.0, 0)),
	Spell.new(FLAME_WAVE, ArcBeam.new(6.5, 90.0, 0)),
]


func _init(p_id: StringName, p_area: Beam) -> void:
	id = p_id
	area = p_area


static func all() -> Array[Spell]:
	return _spells.duplicate()


static func find(id: StringName) -> Spell:
	return _spells[_spells.find_custom(func(spell: Spell) -> bool: return spell.id == id)]
