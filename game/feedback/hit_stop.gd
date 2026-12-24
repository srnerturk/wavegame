class_name HitStop
extends Node
## Freezes the game for an instant. Measured in real time, because game time is what it slows.

const FROZEN_TIME_SCALE := 0.05

var _ends_at_msec := 0


func _process(_delta: float) -> void:
	if Time.get_ticks_msec() >= _ends_at_msec:
		Engine.time_scale = 1.0


func _exit_tree() -> void:
	Engine.time_scale = 1.0


## When freezes overlap, the one that ends last wins.
func freeze(seconds: float) -> void:
	_ends_at_msec = maxi(_ends_at_msec, Time.get_ticks_msec() + roundi(seconds * 1000.0))
	Engine.time_scale = FROZEN_TIME_SCALE
