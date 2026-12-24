class_name DangerMark
extends FloorSeal
## Embers under the floor: the ground they glow on is about to hurt.
## The whole area shows at once, and the glow reaches its edge when the blow lands.

## Just above the floor.
const HEIGHT := 0.08
const MATERIAL := preload("res://game/feedback/danger_mark.tres")


func _init() -> void:
	super()
	material_override = MATERIAL
