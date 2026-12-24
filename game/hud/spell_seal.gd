class_name SpellSeal
extends TextureProgressBar
## The spell the player carries. It fills up again after a cast, and gives a start once it is back.

const POP_SCALE := 1.25
const POP_SECONDS := 0.25

var _was_ready := true


func show_spell(slot: SpellSlot) -> void:
	visible = slot.spell != null
	if not visible:
		return
	texture_under = ItemCard.picture_of(slot.spell.id)
	texture_progress = texture_under
	value = slot.ratio
	if slot.is_ready and not _was_ready:
		scale = Vector2.ONE * POP_SCALE
		create_tween().tween_property(self, "scale", Vector2.ONE, POP_SECONDS)
	_was_ready = slot.is_ready
