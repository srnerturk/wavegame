extends Node
## Plays a run without a window, to measure balance and to find crashes. Started by bot.gd.
## It reaches into private members on purpose: it is a probe, not a part of the game.

const MOST_FRAMES := 60000
const AIM := ["aim_left", "aim_right", "aim_up", "aim_down"]
const MOVE := ["move_left", "move_right", "move_up", "move_down"]
## From here it is worth walking round an enemy.
const NEAR_GAP := 4.0
## How near it goes to an enemy, and from where it steps back.
const ARMS_LENGTH := 2.8
const SHOOTING_DISTANCE := 6.0
## So many are worth scattering a whole drum.
const WORTH_SCATTERING := 3
## In the prologue it walks somewhere else first, up to this long, so that no two runs are alike.
const LONGEST_STRAY_FRAMES := 360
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
var _pushes_out := not OS.get_environment("PUSH").is_empty()
## How often each kind of enemy got through, and how many of it came.
var _blows: Dictionary[StringName, int] = {}
var _came: Dictionary[StringName, int] = {}
var _known: Dictionary[int, bool] = {}
var _fallen := 0
var _slain := 0
var _hearts_lost := 0
var _hearts_lost_in_rooms := 0
var _specials := 0
var _was_ready := false
## Slays everybody before it does what a lesson asks for.
var _learns_late := false
var _lesson_began := 0
var _strays_until := 0
var _stray_place := Vector2.ZERO


func _ready() -> void:
	seed(int(OS.get_environment("SEED")))
	_is_hard = OS.get_environment("MODE") == "hard"
	Run._sword = Run.SWORDS[int(OS.get_environment("SWORD"))]
	if OS.get_environment("MODE") in ["ramparts", "commander"]:
		Run._chapter = ChapterCatalog.FROZEN_RAMPARTS
	if OS.get_environment("MODE") in ["library", "sage"]:
		Run._chapter = ChapterCatalog.SUNKEN_LIBRARY
	if OS.get_environment("MODE") in ["palace", "king"]:
		Run._chapter = ChapterCatalog.BROKEN_PALACE
	if OS.get_environment("MODE") == "crypt":
		Run._chapter = ChapterCatalog.CRYPT
		_learns_late = int(OS.get_environment("SEED")) % 2 == 1
	Run._level = maxi(1, int(OS.get_environment("LEVEL")))
	_run = (load("res://game/run/run.tscn") as PackedScene).instantiate()
	_run.progress_store = MemoryProgressStore.new()
	if OS.get_environment("CANDLES") != "all":
		_run.progress_store.load_progress().strengths.steps.clear()
	if OS.get_environment("CRITICAL") == "never":
		_run.fortune = NeverLucky.new()
	_run.child_entered_tree.connect(_count_death)
	add_child(_run)
	if OS.get_environment("MODE") in ["boss", "commander", "sage", "king"]:
		BossTrial.begin(_run)
	_session = _run._session
	if OS.get_environment("BOONS"):
		_session._open_boons = []
	for id in OS.get_environment("BOONS").split(",", false):
		if BoonCatalog.find(id):
			_session.boons.add(BoonCatalog.find(id))
	if _session.course:
		_session.course.passed.connect(_tell_lesson)
		_stray()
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
	if _session.course:
		print("BOT gravedigger: %.1f s" % ((_frames - _lesson_began) / 60.0))
	print("BOT blows: ", _blows, " of ", _came)
	if _fallen > 0:
		print("BOT edges: %d fell, %d were slain on the floor" % [_fallen, _slain])
	get_tree().quit()


func _watch_enemies() -> void:
	for id in _run._enemies:
		if id in _known:
			continue
		_known[id] = true
		var enemy: Enemy = _run._enemies[id]
		var kind := enemy.scene_file_path.get_file().get_basename()
		_came[kind] = _came.get(kind, 0) + 1
		enemy.struck_prey.connect(func() -> void: _blows[kind] = _blows.get(kind, 0) + 1)


func _count_death(effect: Node) -> void:
	_fallen += int(effect is FallEffect)
	_slain += int(effect is RemainsEffect)


func _tell_lesson(lesson: Lesson) -> void:
	print("BOT lesson %s: %.1f s" % [lesson.id, (_frames - _lesson_began) / 60.0])
	_lesson_began = _frames
	_stray()


func _stray() -> void:
	_strays_until = _frames + randi_range(0, LONGEST_STRAY_FRAMES)
	_stray_place = _run._room.size * Vector2(randf_range(-0.45, 0.45), randf_range(-0.45, 0.45))


func _step() -> void:
	if _run._story.is_telling:
		await _wait(30)
		_run._story._go_on.call()
		_lesson_began = _frames
		return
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


func _fight() -> void:
	_watch_enemies()
	_hearts_lost += _session.hearts.maximum - _session.hearts.current
	_session.hearts.heal(_session.hearts.maximum)
	if _session.course and _session.course.current and _learn(_session.course.current.deed):
		return
	var prey := _nearest_dark_candle() if _is_light_swallowed() else _nearest_enemy()
	if prey == Vector2.INF:
		_steer(MOVE, -Ground.to_plane(_run._player.global_position))
		return
	_steer(AIM, prey)
	if _pushes_out and _take_side(prey):
		return
	var distance := SHOOTING_DISTANCE if Run._sword.shoots else ARMS_LENGTH
	_steer(MOVE, _way_around(prey) if prey.length() > distance else -prey * 0.5)
	if _learns_late and _session.course.current:
		return
	if _session.is_special_ready and _run._enemies.size() > 4 or _session.is_boss_fight:
		_run._on_special_requested()
	if prey.length() < 7.0 and _is_throw_worth_it():
		_run._on_throw_requested()


## Scattered shots are gone, and with them the last one, which alone breaks a shield.
## The other weapons may use their second move whenever it is there.
func _is_throw_worth_it() -> bool:
	var is_blocked := _session.fight._enemies.values().any(
		func(enemy: ArenaSession.Combatant) -> bool: return enemy.shield and enemy.shield.is_intact)
	return _session.shots == 0 or (_run._enemies.size() >= WORTH_SCATTERING and not is_blocked)


## Does what the lesson asks for. Returns whether that is all it does now.
func _learn(deed: Lesson.Deed) -> bool:
	_press("dash", false)
	if _frames < _strays_until:
		var way := _stray_place - Ground.to_plane(_run._player.global_position)
		_steer(MOVE, _way_around(way) if way.length() > 0.5 else Vector2.ZERO)
		return true
	if not _session.course.awaits(deed) or _learns_late and not _is_alone():
		return false
	match deed:
		Lesson.Deed.MEET:
			var way := Ground.to_plane(_run._room.maker_place() - _run._player.global_position)
			_steer(MOVE, _way_around(way) if way.length() > 1.5 else Vector2.ZERO)
			return true
		Lesson.Deed.DASH:
			_press("dash", _frames % 2 == 0)
		Lesson.Deed.SECOND_MOVE:
			_run._on_throw_requested()
		Lesson.Deed.SPECIAL:
			_run._on_special_requested()
	return false


## Nobody is there, and nobody else will come.
func _is_alone() -> bool:
	return _run._enemies.is_empty() and _session.course._fallen == _session.course.current.foes.size()


## Walks round to the far side of an enemy near a gap, so that its blows send it over. Returns whether it does.
func _take_side(prey: Vector2) -> bool:
	var here := Ground.to_plane(_run._player.global_position)
	var way := _run._room.broken_edges.nearest_way_out(here + prey)
	if way == Vector2.ZERO or way.length() > NEAR_GAP:
		return false
	_steer(MOVE, _way_around(prey - way.normalized() * 1.5))
	return true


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
		if _run._boon_screen.visible:
			_pick(_run._boon_screen._cards, 0)
			print("BOT boon: ", _session.boons.boons.back().id)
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
