class_name SpellCast
extends RefCounted
## Everything the outside world needs to show about one spell.

var spell: Spell
var area: PlacedBeam
var enemy_ids: Array[int]


func _init(p_spell: Spell, p_area: PlacedBeam, p_enemy_ids: Array[int]) -> void:
	spell = p_spell
	area = p_area
	enemy_ids = p_enemy_ids
