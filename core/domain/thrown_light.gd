class_name ThrownLight
extends RefCounted
## What a weapon throws as its second move: a crescent of light, this long on its way and this wide.

const METRES_PER_SECOND := 22.0

var reach: float:
	get:
		return _reach

var width: float:
	get:
		return _width

var damage: int:
	get:
		return _damage

var _reach: float
var _width: float
var _damage: int


func _init(p_reach: float, p_width: float, p_damage: int) -> void:
	_reach = p_reach
	_width = p_width
	_damage = p_damage
