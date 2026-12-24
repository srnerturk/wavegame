class_name EdgeFlash
extends ColorRect
## Lights up the screen's edge when a blow lands or is blocked.

const HURT := Color(1.0, 0.1, 0.1)
const BLOCKED := Color(0.3, 0.7, 1.0)
const SECONDS := 0.4


func flash(flash_color: Color) -> void:
	(material as ShaderMaterial).set_shader_parameter("flash_color", flash_color)
	create_tween().tween_method(_set_amount, Preferences.flash_share, 0.0, SECONDS)


func _set_amount(amount: float) -> void:
	(material as ShaderMaterial).set_shader_parameter("amount", amount)
