class_name IceWaveEffect
extends SpellEffect
## Frost runs over the floor and crystals burst out behind it, ring by ring.

const GROUND := preload("res://game/feedback/spells/frost_ground.gdshader")


func _show() -> void:
	_cover_floor(GROUND, ICE)
	add_child(FrostRing.create(_area.reach))
	add_child(LightDust.create_around(_area.reach, ICE.lerp(Color.WHITE, 0.4)))
	add_child(BlastEffect.create(_area.reach, ICE))
	_flash(ICE, Vector2.ZERO)
