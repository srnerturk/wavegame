class_name SpecialSeal
extends TextureProgressBar
## An iron sun that turns to light as enemies fall, and beats once it is ready.

const BEAT_SCALE := 1.1
const BEAT_SECONDS := 0.45

var _beating: Tween


func show_charge(ratio: float, is_ready: bool) -> void:
	value = ratio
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
