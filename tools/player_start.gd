extends SceneTree
## Starts player_bot.gd, once the autoloads that the game's classes need are there.


func _initialize() -> void:
	await process_frame
	root.add_child((load("res://tools/player_bot.gd") as GDScript).new())
