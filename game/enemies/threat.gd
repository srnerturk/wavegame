@abstract
class_name Threat
extends Node3D
## Something an enemy left behind that can still hurt its prey.

signal struck_prey

var prey: Node3D
var relief := Relief.new()


## Whether it harms the prey within this time, if the prey stays where it is. What burns already
## does not count.
@abstract func is_about_to_strike(seconds: float) -> bool


func _distance_to_prey() -> float:
	return Ground.to_plane(prey.global_position - global_position).length()
