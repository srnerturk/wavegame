class_name BellRinger
extends RangedEnemy
## Does not fight. Its bell calls the statues back, so whoever leaves it alive fights them all again.

signal bell_rung

const SWING_SECONDS := 1.2
const PAUSE_SECONDS := 3.0
const FIRST_PAUSE_SECONDS := 1.0
## How far the wave of its sound is seen.
const WAVE_RADIUS := 9.0

var _swing_seconds := 0.0
var _pause_seconds := FIRST_PAUSE_SECONDS


func _act(delta: float) -> void:
	_pause_seconds = maxf(0.0, _pause_seconds - delta)
	if _swing_seconds > 0.0:
		_swing_seconds -= delta
		if _swing_seconds <= 0.0:
			_pause_seconds = PAUSE_SECONDS
			bell_rung.emit()
	elif _take_position(delta) and _pause_seconds == 0.0:
		_swing_seconds = SWING_SECONDS
		_start_attack()
