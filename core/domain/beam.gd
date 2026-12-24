@abstract
class_name Beam
extends RefCounted
## Light released by a sword. It is the attack itself: whatever it covers is hit.
## Beams never change; every operation returns a new one.

var reach: float:
	get:
		return _reach

var damage: int:
	get:
		return _damage

var is_finisher: bool:
	get:
		return _is_finisher

var _reach: float
var _damage: int
var _is_finisher: bool


func _init(p_reach: float, p_damage: int, p_is_finisher: bool) -> void:
	_reach = p_reach
	_damage = p_damage
	_is_finisher = p_is_finisher


## Positions are on the ground plane. A target counts as covered when any part of its body is.
@abstract func covers(
	origin: Vector2, direction: Vector2, target: Vector2, target_radius: float
) -> bool


## What it does to somebody it covers.
func damage_to(_origin: Vector2, _target: Vector2, _target_radius: float) -> int:
	return _damage


## Grows the way this shape grows: an arc opens, a line thickens, a burst spreads.
@abstract func widened(factor: float) -> Beam


@abstract func lengthened(factor: float) -> Beam


## The weaker beams that split off this one.
@abstract func forked(origin: Vector2, direction: Vector2) -> Array[PlacedBeam]


## The weaker beam that comes back from a wall. Null when no wall is close enough.
@abstract func reflected(origin: Vector2, direction: Vector2, walls: WallProbe) -> PlacedBeam


@abstract func with_damage(new_damage: int) -> Beam


@abstract func as_finisher() -> Beam


func halved() -> Beam:
	return with_damage(roundi(_damage / 2.0))
