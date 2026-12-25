class_name VotiveCandles
extends Node3D
## A few candles that wait in the dark until somebody's light kindles them.

const FLARE_SECONDS := 0.5
## A flame leaps up before it settles.
const FLARE_SIZE := 1.7

var is_lit := true
## How much of its light it gives right now.
var strength := 1.0:
	set(value):
		strength = value
		_burn(_size)

var _tween: Tween
var _size := 1.0

@onready var _fire: Node3D = $Fire
@onready var _light: OmniLight3D = $Fire/Light
@onready var _energy := _light.light_energy


func snuff() -> void:
	is_lit = false
	_stop()
	_fire.hide()


## A flame that burns already flares up.
func kindle() -> void:
	is_lit = true
	_stop()
	_fire.show()
	_burn(FLARE_SIZE)
	_tween = create_tween()
	_tween.tween_method(_burn, FLARE_SIZE, 1.0, FLARE_SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _burn(size: float) -> void:
	_size = size
	_fire.scale = Vector3.ONE * size
	_light.light_energy = _energy * size * strength


func _stop() -> void:
	if _tween:
		_tween.kill()
