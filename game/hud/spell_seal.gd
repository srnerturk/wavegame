class_name SpellSeal
extends CooldownSeal
## The spell the player carries. Hidden until there is one.


func show_spell(slot: SpellSlot) -> void:
	visible = slot.spell != null
	if not visible:
		return
	_icon.texture = ItemCard.picture_of(slot.spell.id)
	show_ratio(slot.ratio)
