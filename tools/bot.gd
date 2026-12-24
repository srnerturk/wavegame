extends SceneTree
## Starts the bot. The game's classes need its autoloads, which come after this script is read, so
## the bot itself is loaded later.


func _initialize() -> void:
	await process_frame
	root.add_child((load("res://tools/bot_player.gd") as GDScript).new())
