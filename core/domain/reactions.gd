class_name Reactions
extends RefCounted
## Which spells and items finish what the other one started.

const PARTNERS: Dictionary[StringName, Array] = {
	Spell.ICE_WAVE: [ItemCatalog.EMBER_SEED, ItemCatalog.CHAIN_SPARK],
	Spell.FLAME_WAVE: [ItemCatalog.EMBER_SEED, ItemCatalog.LIGHT_TRAIL],
}


static func exists(spell_id: StringName, item_id: StringName) -> bool:
	return item_id in PARTNERS.get(spell_id, [])
