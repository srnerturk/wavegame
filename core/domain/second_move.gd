class_name SecondMove
extends RefCounted
## What a weapon can do beside its series, again and again after a while.

enum Kind {
	THROW,  ## A light that flies ahead.
	RECALL,  ## The same, but it stays where it ends and comes back when called.
	FAN,  ## Several lights at once.
	LEAP,  ## A jump that strikes all around where it lands.
	PULL,  ## A strike that draws in whoever it reaches.
	SCATTER,  ## Every shot that is left, at once. It returns when the weapon is loaded.
}

var kind: Kind:
	get:
		return _kind

## How far it flies, leaps or pulls.
var reach: float:
	get:
		return _reach

## How wide it is on its way. For a leap, how far it strikes around its landing.
var width: float:
	get:
		return _width

var damage: int:
	get:
		return _damage

var cooldown_seconds: float:
	get:
		return _cooldown_seconds

var _kind: Kind
var _reach: float
var _width: float
var _damage: int
var _cooldown_seconds: float


func _init(p_kind: Kind, p_reach: float, p_width: float, p_damage: int, p_cooldown_seconds: float) -> void:
	_kind = p_kind
	_reach = p_reach
	_width = p_width
	_damage = p_damage
	_cooldown_seconds = p_cooldown_seconds
