class_name Burn
extends RefCounted
## Fire on one enemy. It bites a few times, and may leap to those who stand close.

const SECONDS := 4.0
const SECONDS_PER_BITE := 0.5
const DAMAGE := 2
## A boss is a single target, so its fire has to make up for the crowd.
const BOSS_FACTOR := 4
## Between the edges of two bodies.
const LEAP_DISTANCE := 1.2

## Only the first fire leaps. One that was caught from a neighbour stays where it is.
var leaps: bool

var is_over: bool:
	get:
		return _bites_left == 0

var _bites_left := roundi(SECONDS / SECONDS_PER_BITE)
var _seconds_until_bite := SECONDS_PER_BITE


func _init(p_leaps: bool) -> void:
	leaps = p_leaps


## Returns whether it bites now.
func tick(delta: float) -> bool:
	_seconds_until_bite -= delta
	if _seconds_until_bite > 0.0:
		return false
	_seconds_until_bite += SECONDS_PER_BITE
	_bites_left -= 1
	return true
