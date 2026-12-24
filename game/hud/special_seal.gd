class_name SpecialSeal
extends ForgedSeal
## An iron sun that turns to light as enemies fall, and beats once it is ready.

const DARK := preload("res://content/interface/sun_seal.png")
const LIT := preload("res://content/interface/sun_seal_lit.png")
const BEAT_SCALE := 1.06
const BEAT_SECONDS := 0.45

var _beating: Tween


func show_charge(ratio: float, is_ready: bool) -> void:
	value = ratio
	_show_ready(is_ready)
	_icon.texture = LIT if is_ready else DARK
	if is_ready == (_beating != null):
		return
	if is_ready:
		_beat()
	else:
		_beating.kill()
		_beating = null
		scale = Vector2.ONE


func _beat() -> void:
	_beating = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	_beating.tween_property(self, "scale", Vector2.ONE * BEAT_SCALE, BEAT_SECONDS)
	_beating.tween_property(self, "scale", Vector2.ONE, BEAT_SECONDS)
