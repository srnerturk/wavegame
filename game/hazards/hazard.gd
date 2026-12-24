@abstract
class_name Hazard
extends Area3D
## A part of the room that hurts whoever stands in it, friend or foe.

signal player_struck
signal enemies_struck(ids: Array[int])
## From now on it hurts nobody.
signal calmed

var _is_shut_down := false


## The room is won, so it stops being dangerous.
func shut_down() -> void:
	_is_shut_down = true
	_show_harmless()
	calmed.emit()


## On a terrace one sees it up there. Its zone stays on the plane, where all bodies meet.
func stand_at(height: float) -> void:
	for child in get_children():
		if child is Node3D and not child is CollisionShape3D:
			child.position.y += height


@abstract func _show_harmless() -> void


## The player's own invulnerability decides how often they are hurt.
func _strike_overlapping(may_strike: Callable) -> void:
	var ids: Array[int] = []
	for body in get_overlapping_bodies():
		if body is Player:
			player_struck.emit()
		elif may_strike.call(body.get_instance_id()):
			ids.append(body.get_instance_id())
	if not ids.is_empty():
		enemies_struck.emit(ids)
