extends SceneTree
## Takes the pictures for tools/look.sh and measures how long a frame takes.

const RUN := "res://game/run/run.tscn"
const FRAMES := 60

var _folder := OS.get_environment("LOOK_FOLDER")


func _initialize() -> void:
	await process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	process_frame.connect(_protect_player)
	await _show("res://game/menu/main_menu.tscn")
	await _shoot("menu")
	var run_script: GDScript = load("res://game/run/run.gd")
	run_script._sword = run_script.SWORDS[0]
	for chapter: StringName in [&"fading_cathedral", &"frozen_ramparts", &"sunken_library"]:
		run_script._chapter = chapter
		seed(7)
		await _begin_run()
		await _wait(3.0)
		await _shoot(chapter + "_fight")
		current_scene._player.slash_requested.emit()
		await _wait(0.06)
		await _shoot(chapter + "_blow", 1)
		await _show_critical(chapter)
		await _show_awakening(chapter)
		await _show_victory(chapter)
		current_scene._session.skip_to_boss()
		current_scene._enter_room()
		await _wait(2.5)
		await _shoot(chapter + "_boss")
	quit()


## A blow that bursts into light. Older versions know none.
func _show_critical(chapter: StringName) -> void:
	if not "fortune" in current_scene or current_scene._enemies.is_empty():
		return
	await _wait(0.8)
	var player: Node3D = current_scene._player
	var ahead := Vector3(player.aim.x, 0.0, player.aim.y)
	current_scene._enemies.values()[0].global_position = player.global_position + ahead * 1.8
	var swing: RefCounted = current_scene._session.fight.try_swing(
		Vector2(player.global_position.x, player.global_position.z), player.aim)
	current_scene._release(swing.as_critical(), 0)
	await _wait(0.1)
	await _shoot(chapter + "_critical", 1)


## A hall that lights up during the fight, half won and all won. Older versions have none.
func _show_awakening(chapter: StringName) -> void:
	var room: Node = current_scene._room
	if not "awakening" in room or not room.awakening:
		return
	for stage: Array in [[0.5, "_half"], [1.0, "_lit"]]:
		room.awakening.follow(stage[0])
		await _wait(2.0)
		await _shoot(chapter + stage[1])


## The moment after the last enemy fell. Older versions let it pass in silence.
func _show_victory(chapter: StringName) -> void:
	if not current_scene.has_method("_celebrate_room"):
		return
	for enemy: Node3D in current_scene._enemies.values():
		current_scene._show_remains(enemy, Vector2.RIGHT, Color.WHITE)
	current_scene._enemies.clear()
	current_scene._celebrate_room()
	await _wait(0.25)
	await _shoot(chapter + "_won", 1)


## Nobody dies or turns red in a picture, and a window that loses the focus does not pause it.
func _protect_player() -> void:
	if current_scene and current_scene.scene_file_path == RUN and current_scene._session:
		current_scene._session.hearts.raise_shield()
		if current_scene._pause_screen.visible:
			current_scene._pause_screen.close()


## With progress of its own, so that the pictures stay away from the player's.
func _begin_run() -> void:
	var run: Node = (load(RUN) as PackedScene).instantiate()
	run.progress_store = (load("res://adapters/memory_progress_store.gd") as GDScript).new()
	current_scene.free()
	root.add_child(run)
	current_scene = run
	await _wait(1.2)


func _show(path: String) -> void:
	change_scene_to_file(path)
	await _wait(1.2)


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _shoot(title: String, frames := FRAMES) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_folder.path_join(title + ".png"))
	# Saving the picture took long; that frame does not count.
	await process_frame
	var began := Time.get_ticks_usec()
	for i in frames:
		await process_frame
	var shown := (Time.get_ticks_usec() - began) / 1000.0 / frames
	# Drawn but not shown, a frame does not wait for the screen.
	began = Time.get_ticks_usec()
	for i in frames:
		RenderingServer.force_draw(false, 1.0 / 60.0)
	print("LOOK %-24s %.2f ms, only drawn %.2f ms, %s" % [
		title, shown, (Time.get_ticks_usec() - began) / 1000.0 / frames, root.size])
