class_name Scenery
extends Node3D
## A model of the dungeon that wears the game's own shader.


func _ready() -> void:
	ToonLook.dress(self)
