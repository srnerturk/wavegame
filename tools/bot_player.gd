extends Node
## Plays a run without a window, to measure balance and to find crashes. Started by bot.gd.
## It reaches into private members on purpose: it is a probe, not a part of the game.

const MOST_FRAMES := 60000
const AIM := ["aim_left", "aim_right", "aim_up", "aim_down"]
const MOVE := ["move_left", "move_right", "move_up", "move_down"]
const State := RunSession.State


## No blow is ever critical.
class NeverLucky:
	extends RandomSource

	func pick_index(count: int) -> int:
		return count - 1


var _run: Run
var _session: RunSession
var _is_hard: bool
var _frames := 0
var _room_began := 0
var _hearts_lost := 0
var _hearts_lost_in_rooms := 0
var _specials := 0
var _was_ready := false


func _ready() -> void:
	seed(int(OS.get_environment("SEED")))
	_is_hard = OS.get_environment("MODE") == "hard"
	Run._sword = Run.SWORDS[int(OS.get_environment("SWORD"))]
	if OS.get_environment("MODE") in ["ramparts", "commander"]:
		Run._chapter = ChapterCatalog.FROZEN_RAMPARTS
	if OS.get_environment("MODE") in ["library", "sage"]:
		Run._chapter = ChapterCatalog.SUNKEN_LIBRARY
	if OS.get_environment("MODE") == "palace":
		Run._chapter = ChapterCatalog.BROKEN_PALACE
	Run._level = maxi(1, int(OS.get_environment("LEVEL")))
	_run = (load("res://game/run/run.tscn") as PackedScene).instantiate()
	if OS.get_environment("CRITICAL") == "never":
		_run.fortune = NeverLucky.new()
	add_child(_run)
	if OS.get_environment("MODE") in ["boss", "commander", "sage"]:
		BossTrial.begin(_run)
	_session = _run._session
	_run._player._aims_with_mouse = false
	# Frozen moments last real time, which means nothing here.
	_run._time.process_mode = Node.PROCESS_MODE_DISABLED
	_press("slash", true)
	while _session.state != State.ENDED and _frames < MOST_FRAMES:
		await _step()
	_press("slash", false)
	await _wait(60)
	print("BOT end: level %d, hearts lost %d in rooms and %d to the boss, won %s, score %d, %.0f s, %d specials, items %s" % [
		Run._level, _hearts_lost_in_rooms, _hearts_lost, _session.did_win, _session.total_score, _frames / 60.0, _specials,
		_session.inventory.items.map(func(item: Item) -> StringName: return item.id)])
	get_tree().quit()


func _step() -> void:
	_specials += int(_was_ready and not _session.is_special_ready)
	_was_ready = _session.is_special_ready
	match _session.state:
		State.FIGHTING:
			await _wait(1)
			_fight()
		State.DOOR_OPEN:
			print("BOT room %d (%s): %.1f s, hearts lost %d, gold %d" % [
				_session.room_number, _session.layout, (_frames - _room_began) / 60.0, _hearts_lost,
				_session.wallet.balance])
			if _is_hard and _session.offers_chest:
				await _open_chest()
			await _leave_room()
			_room_began = _frames
			_hearts_lost_in_rooms += _hearts_lost
			_hearts_lost = 0
		State.SHOPPING:
			await _wait(30)
			var gold := _session.wallet.balance
			if OS.get_environment("BUYS") != "nothing":
				_pick_all(_run._shop_screen._cards)
			print("BOT shop: gold %d, left %d, items %d" % [
				gold, _session.wallet.balance, _session.inventory.items.size()])
			var is_hard := _is_hard and _session.offers_hard_door
			(_run._shop_screen._leave_hard if is_hard else _run._shop_screen._leave).pressed.emit()
			await _wait(30)
		State.REWARD:
			await _wait(30)
			_pick(_run._reward_screen._cards, 0)
			await _wait(30)
		State.LEARNING:
			await _wait(30)
			_pick(_run._spell_screen._cards, int(OS.get_environment("SEED")) % 2)
			await _wait(30)
			print("BOT spell: ", _session.spells.spell.id)


func _fight() -> void:
	_hearts_lost += _session.hearts.maximum - _session.hearts.current
	_session.hearts.heal(_session.hearts.maximum)
	var prey := _nearest_dark_candle() if _is_light_swallowed() else _nearest_enemy()
	if prey == Vector2.INF:
		_steer(MOVE, -Ground.to_plane(_run._player.global_position))
		return
	_steer(AIM, prey)
	_steer(MOVE, _way_around(prey) if prey.length() > 2.8 else -prey * 0.5)
	if _session.is_special_ready and _run._enemies.size() > 4 or _session.is_boss_fight:
		_run._on_special_requested()
	if prey.length() < 7.0:
		_run._on_throw_requested()
	if prey.length() < 4.0:
		_run._on_spell_requested()


## Follows the paths of the room, so that a pillar in between does not stop the bot for good.
func _way_around(prey: Vector2) -> Vector2:
	var from := _run._player.global_position
	var path := NavigationServer3D.map_get_path(
		_run.get_world_3d().navigation_map, from, from + Ground.to_world(prey), true)
	for point in path:
		var step := Ground.to_plane(point - from)
		if step.length() > 0.5:
			return step
	return prey


func _open_chest() -> void:
	_run._player.place_at(_run._room.chest_place() + Vector3(1.1, 0.0, 1.1))
	_steer(MOVE, Vector2.ZERO)
	await _wait(roundi(CursedChest.HOLD_SECONDS * 60.0) + 10)
	print("BOT chest: %s" % ("is stuck" if _session.offers_chest else "opened"))


func _leave_room() -> void:
	var x := 5.0 if _is_hard and _session.offers_hard_door else 0.0
	_run._player.place_at(Vector3(x, 0.0, 3.0 - _run._room.size.y / 2.0))
	for i in 300:
		if _session.state != State.DOOR_OPEN:
			break
		_steer(MOVE, Vector2(x - _run._player.global_position.x, -1.0))
		await _wait(1)
	_steer(MOVE, Vector2.ZERO)
	if _session.state == State.DOOR_OPEN:
		print("BOT is stuck at the door")
		_frames = MOST_FRAMES


func _is_light_swallowed() -> bool:
	var boss := _session.fight.boss
	return boss != null and boss.swallowed != null and boss.swallowed.protects


func _nearest_dark_candle() -> Vector2:
	var nearest := Vector2.INF
	for stand in _run._room.candelabra():
		var offset := Ground.to_plane(stand.global_position - _run._player.global_position)
		if not stand.is_lit and offset.length() < nearest.length():
			nearest = offset
	return nearest


func _nearest_enemy() -> Vector2:
	var nearest := Vector2.INF
	for enemy: Enemy in _run._enemies.values():
		var offset := Ground.to_plane(enemy.global_position - _run._player.global_position)
		if offset.length() < nearest.length():
			nearest = offset
	return nearest


func _pick(cards: Node, index: int) -> void:
	(cards.get_child(index) as ItemCard).pressed.emit()


func _pick_all(cards: Node) -> void:
	for card: ItemCard in cards.get_children():
		if not card.disabled:
			card.pressed.emit()


func _wait(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
		_frames += 1
		Engine.time_scale = 1.0


func _press(action: String, is_pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = is_pressed
	Input.parse_input_event(event)


## The camera looks at the room from a corner, so the ground is turned against the screen.
func _steer(actions: Array, direction: Vector2) -> void:
	var stick := direction.normalized().rotated(deg_to_rad(45.0))
	var strengths := [-stick.x, stick.x, -stick.y, stick.y]
	for i in 4:
		if strengths[i] > 0.0:
			Input.action_press(actions[i], strengths[i])
		else:
			Input.action_release(actions[i])
