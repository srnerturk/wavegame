class_name SwordResource
extends Resource
## Editable sword values, translated into the domain's Sword.

@export var reach := 4.0
@export var arc_degrees := 120.0
@export var damage := 10
@export var swings_per_second := 2.5


func to_sword() -> Sword:
	return Sword.new(reach, arc_degrees, damage, swings_per_second)
