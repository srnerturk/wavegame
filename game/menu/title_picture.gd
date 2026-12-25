class_name TitlePicture
extends TextureRect
## The knight over the ruined city. What is near moves a little against what is far as the mouse
## does, and the sword, the black sun and the mist are alive.

## How quickly it follows the mouse.
const FOLLOW_SPEED := 2.5
## Without a mouse it sways by itself.
const SWAY := Vector2(0.35, 0.2)
const SWAY_SECONDS := 17.0

var _look := Vector2.ZERO
var _seconds := 0.0


func _process(delta: float) -> void:
	_seconds += delta
	var view := get_viewport_rect().size
	var mouse := (get_viewport().get_mouse_position() / view * 2.0 - Vector2.ONE).clamp(-Vector2.ONE, Vector2.ONE)
	var way := TAU * _seconds / SWAY_SECONDS
	var wanted := mouse * (Vector2.ONE - SWAY) + SWAY * Vector2(sin(way), cos(way * 0.7))
	_look = _look.lerp(wanted, 1.0 - exp(-FOLLOW_SPEED * delta))
	(material as ShaderMaterial).set_shader_parameter(&"look", _look)
