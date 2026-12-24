class_name SpellSeal
extends CooldownSeal
## The spell the player carries. Hidden until there is one.


func show_spell(slot: SpellSlot) -> void:
	visible = slot.spell != null
	if not visible:
		return
	texture_under = ItemCard.picture_of(slot.spell.id)
	texture_progress = texture_under
	show_ratio(slot.ratio)
