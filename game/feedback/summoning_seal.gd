class_name SummoningSeal
extends FloorSeal
## The seal an enemy climbs out of. Its light is violet, because red belongs to danger.

const MATERIAL := preload("res://game/feedback/summoning_seal.tres")


func _init() -> void:
	super()
	material_override = MATERIAL


func _ready() -> void:
	fill(Enemy.EMERGE_SECONDS)
