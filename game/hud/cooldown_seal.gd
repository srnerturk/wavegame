class_name CooldownSeal
extends ForgedSeal
## Fills up while something returns, and gives a start once it is back.

const POP_SCALE := 1.2
const POP_SECONDS := 0.25


func show_ratio(ratio: float) -> void:
	if ratio >= 1.0 and value < 1.0:
		scale = Vector2.ONE * POP_SCALE
		create_tween().tween_property(self, "scale", Vector2.ONE, POP_SECONDS)
	value = ratio
	_show_ready(ratio >= 1.0)
