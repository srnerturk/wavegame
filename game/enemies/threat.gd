class_name Threat
extends Node3D
## Something an enemy left behind that can still hurt its prey.

signal struck_prey

var prey: Node3D


func _distance_to_prey() -> float:
	return Ground.to_plane(prey.global_position - global_position).length()
