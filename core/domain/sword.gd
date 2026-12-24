class_name Sword
extends RefCounted
## What a sword's plain swing looks like before the series and combo change it.

var reach: float:
	get:
		return _reach

var arc_degrees: float:
	get:
		return _arc_degrees

var damage: int:
	get:
		return _damage

var seconds_per_swing: float:
	get:
		return 1.0 / _swings_per_second

var _reach: float
var _arc_degrees: float
var _damage: int
var _swings_per_second: float


func _init(p_reach: float, p_arc_degrees: float, p_damage: int, p_swings_per_second: float) -> void:
	_reach = p_reach
	_arc_degrees = p_arc_degrees
	_damage = p_damage
	_swings_per_second = p_swings_per_second
