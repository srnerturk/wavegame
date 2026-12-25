class_name Sword
extends RefCounted
## A sword is the beam of its plain swing, its rhythm, what it throws and its special attack.

var beam: Beam:
	get:
		return _beam

var special: Beam:
	get:
		return _special

## Null for a weapon that throws nothing.
var thrown: ThrownLight:
	get:
		return _thrown

var seconds_per_swing: float:
	get:
		return 1.0 / _swings_per_second

var _beam: Beam
var _swings_per_second: float
var _special: Beam
var _thrown: ThrownLight


func _init(
	p_beam: Beam, p_swings_per_second: float, p_special: Beam, p_thrown: ThrownLight = null
) -> void:
	_beam = p_beam
	_swings_per_second = p_swings_per_second
	_special = p_special
	_thrown = p_thrown
