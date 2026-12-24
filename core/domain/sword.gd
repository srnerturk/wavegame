class_name Sword
extends RefCounted
## A sword is the beam of its plain swing, its rhythm and its special attack.

var beam: Beam:
	get:
		return _beam

var special: Beam:
	get:
		return _special

var seconds_per_swing: float:
	get:
		return 1.0 / _swings_per_second

var _beam: Beam
var _swings_per_second: float
var _special: Beam


func _init(p_beam: Beam, p_swings_per_second: float, p_special: Beam) -> void:
	_beam = p_beam
	_swings_per_second = p_swings_per_second
	_special = p_special
