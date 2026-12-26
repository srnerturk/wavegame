class_name TimeControl
extends Node
## The only place that bends time. Measured in real time, because game time is what it bends.

const FROZEN_SCALE := 0.05
## After a freeze the world moves for this many times as long before the next one, unless that is stronger.
const MOVING_SHARE := 1.5

var _frozen_until_msec := 0
## How strong the last freeze was, and until when no weaker one may follow.
var _last_freeze := 0.0
var _moves_until_msec := 0
var _slow_until_msec := 0
var _slow_scale := 1.0
var _paused_at_msec := 0


func _process(_delta: float) -> void:
	_apply()


## Real time goes on while the game is paused. What was left of a freeze is left afterwards too.
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_PAUSED:
			_paused_at_msec = Time.get_ticks_msec()
			Engine.time_scale = 1.0
		NOTIFICATION_UNPAUSED:
			var missed := Time.get_ticks_msec() - _paused_at_msec
			_frozen_until_msec += missed
			_moves_until_msec += missed
			_slow_until_msec += missed
			_apply()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


## An instant of stillness. Freezes do not add up: neither a crowd nor the quickest weapon makes the fight stutter.
func freeze(seconds: float) -> void:
	if Time.get_ticks_msec() < _moves_until_msec and seconds <= _last_freeze:
		return
	_last_freeze = seconds
	_moves_until_msec = _msec_from_now(seconds * (1.0 + MOVING_SHARE))
	_frozen_until_msec = maxi(_frozen_until_msec, _msec_from_now(seconds))
	_apply()


## Slow motion. Freezes still work inside it.
func slow(seconds: float, time_scale: float) -> void:
	_slow_until_msec = _msec_from_now(seconds)
	_slow_scale = time_scale
	_apply()


func _apply() -> void:
	var now := Time.get_ticks_msec()
	if now < _frozen_until_msec:
		Engine.time_scale = FROZEN_SCALE
	elif now < _slow_until_msec:
		Engine.time_scale = _slow_scale
	else:
		Engine.time_scale = 1.0


func _msec_from_now(seconds: float) -> int:
	return Time.get_ticks_msec() + roundi(seconds * 1000.0)
