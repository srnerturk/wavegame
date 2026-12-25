class_name Sword
extends RefCounted
## A sword is the beam of its plain swing, its rhythm, its second move and its special attack.

var beam: Beam:
	get:
		return _beam

var special: Beam:
	get:
		return _special

## Null for a weapon without one.
var second_move: SecondMove:
	get:
		return _second_move

var seconds_per_swing: float:
	get:
		return 1.0 / _swings_per_second

var _beam: Beam
var _swings_per_second: float
var _special: Beam
var _second_move: SecondMove


func _init(
	p_beam: Beam, p_swings_per_second: float, p_special: Beam, p_second_move: SecondMove = null
) -> void:
	_beam = p_beam
	_swings_per_second = p_swings_per_second
	_special = p_special
	_second_move = p_second_move
