class_name LightShield
extends RefCounted
## Light around a boss that takes every blow in his place. Many blows wear it down, a guard hurled at him
## breaks it at once, and after a while it is back.

const BLOWS := 12
const DOWN_SECONDS := 9.0
## How far a guard still flies at him, and how far beside him it may pass.
const HURLED_FROM := 4.5
const HALF_WIDTH := 1.3
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var is_up: bool:
	get:
		return _blows_left > 0

## How much of it is left, from 0 to 1.
var share: float:
	get:
		return float(_blows_left) / BLOWS

var _blows_left := BLOWS
var _down_seconds := 0.0


static func is_met(guard: Vector2, direction: Vector2, bearer: Vector2) -> bool:
	var offset := (bearer - guard).rotated(-direction.angle())
	return offset.x >= 0.0 and offset.x <= HURLED_FROM and absf(offset.y) <= HALF_WIDTH


func wear_down() -> void:
	_blows_left -= 1
	if not is_up:
		shatter()


func shatter() -> void:
	_blows_left = 0
	_down_seconds = DOWN_SECONDS


func tick(delta: float) -> void:
	if is_up:
		return
	_down_seconds -= delta
	if _down_seconds <= TIME_TOLERANCE:
		_blows_left = BLOWS
