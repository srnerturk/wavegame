class_name EnemyKind
extends RefCounted
## What the rules know about one kind of enemy.

const UNLIMITED := 1000

var id: StringName
var health: int
var points: int
## Share of a room's budget taken by one of them.
var cost := 1.0
## The room that introduces this kind.
var first_room := 1
var max_alive := UNLIMITED
var pack_size := 1
## Horde kinds make up the crowd, the others are spread among them.
var is_horde := false
var has_shield := false
var is_boss := false


func _init(p_id: StringName, p_health: int, p_points: int) -> void:
	id = p_id
	health = p_health
	points = p_points


func as_horde(p_cost: float, p_pack_size: int) -> EnemyKind:
	is_horde = true
	cost = p_cost
	pack_size = p_pack_size
	return self


func as_special(p_cost: float, p_first_room: int, p_max_alive: int) -> EnemyKind:
	cost = p_cost
	first_room = p_first_room
	max_alive = p_max_alive
	return self


func as_boss() -> EnemyKind:
	is_boss = true
	return self


func with_shield() -> EnemyKind:
	has_shield = true
	return self
