extends SceneTree
## Measures for tools/hitch.sh how long the worst frame takes when something is used for the first
## time in a fight, and again when it is used for the second time.

## Long enough for the second wave and the scar of a special.
const WATCH_SECONDS := 1.8

var _run: Node


func _initialize() -> void:
	await process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var rehearsal: GDScript = load("res://game/run/rehearsal.gd")
	rehearsal.is_done = OS.get_environment("REHEARSE") != "1"
	var run_script: GDScript = load("res://game/run/run.gd")
	run_script._sword = run_script.SWORDS[0]
	_run = (load("res://game/run/run.tscn") as PackedScene).instantiate()
	_run.progress_store = (load("res://adapters/memory_progress_store.gd") as GDScript).new()
	var began := Time.get_ticks_msec()
	root.add_child(_run)
	current_scene = _run
	while not rehearsal.is_done:
		await process_frame
	print("HITCH ready after %d ms" % (Time.get_ticks_msec() - began))
	process_frame.connect(_protect_player)
	await create_timer(3.0).timeout
	print("HITCH %-12s %6.1f ms" % ["standing", await _worst(func() -> void: pass)])
	for title: String in ["blow", "dash", "critical", "throw", "ice_wave", "flame_wave", "special"]:
		var first: float = await _worst(_use.bind(title))
		var second: float = await _worst(_use.bind(title))
		print("HITCH %-12s %6.1f ms at first, %6.1f ms again" % [title, first, second])
	quit()


func _use(title: String) -> void:
	var player: Node = _run._player
	match title:
		"blow":
			_run._on_slash_requested()
		"dash":
			_run._on_dash_started(player.aim)
		"critical":
			var place := Vector2(player.global_position.x, player.global_position.z)
			var swing: RefCounted = _run._session.fight.try_swing(place, player.aim)
			if swing:
				_run._release(swing.as_critical(), 0)
		"throw":
			_run._on_throw_requested()
		"special":
			_run._session._charge.add_rooms(9.0)
			_run._on_special_requested()
		_:
			var spell: GDScript = load("res://core/domain/spell.gd")
			for known: RefCounted in spell.all():
				if known.id == StringName(title):
					_run._session.spells.learn(known)
			_run._session.spells.tick(1000.0)
			_run._on_spell_requested()


func _worst(use: Callable) -> float:
	var worst := 0
	var last := Time.get_ticks_usec()
	var end := last + int(WATCH_SECONDS * 1e6)
	use.call()
	while last < end:
		await process_frame
		var now := Time.get_ticks_usec()
		worst = maxi(worst, now - last)
		last = now
	return worst / 1000.0


## Nobody dies while it is measured, and a window without the focus does not pause it.
func _protect_player() -> void:
	if _run._session:
		_run._session.hearts.raise_shield()
	if _run._pause_screen.visible:
		_run._pause_screen.close()
