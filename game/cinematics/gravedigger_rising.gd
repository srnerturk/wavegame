class_name GravediggerRising
extends BossEntrance
## The gate falls shut, fresh earth spreads over the floor, and out of it climbs the gravedigger. Short: he is
## in a hurry to bury somebody.

const GATE := &"gate_slam"
const EARTH := &"floor_cracks"
const EARTH_SECONDS := 1.4


func _lead_up(tween: Tween) -> void:
	heard.emit(GATE)
	_cross_floor(tween, EARTH, EARTH_SECONDS)
