extends Node
## Plays like a person: it sees only what the picture shows, needs time to react, misses, gets greedy and dies.
## Started by career.sh, which explains how. Prints one line of JSON for every run.
## It reaches into private members on purpose: it is a probe, not a part of the game.

const Profile := preload("res://tools/player_profile.gd")
const Choices := preload("res://tools/player_choices.gd")
const Eyes := preload("res://tools/player_eyes.gd")
const State := RunSession.State

const AIM: Array[String] = ["aim_left", "aim_right", "aim_up", "aim_down"]
const MOVE: Array[String] = ["move_left", "move_right", "move_up", "move_down"]
## It thinks twelve times a second.
const THINK_TICKS := 5
const DIRECTIONS := 12
const STEP := 1.6
const DASH_LENGTH := Player.DASH_SPEED * Dash.ACTIVE_SECONDS
## A dash this shortly before the blow is a perfect one.
const LAST_MOMENT := 0.17
const SECOND_LOOK_SECONDS := 0.6
const MORE_GREED_SECONDS := 0.2
const FOLLOW_UP_SHARE := 0.6
const CROWD_RADIUS := 3.0
const NEAREST_STAND := 1.7
const FARTHEST_STAND := 6.5
## Nobody was struck for so long: something is in between.
const IMPATIENT_SECONDS := 5.0
## A guess of what came before somebody gets to a level, until careers tell better.
const DEFEATS_BEFORE_A_VICTORY := 2
const ROOMS_BEFORE_A_DEFEAT := 5
const BOSS_WAX := 5
## Then the run counts as stuck.
const STUCK_SECONDS := 90.0
const LONGEST_RUN_SECONDS := 1500.0
const LONGEST_RUN_MSEC := 90000
#

## Slow motion by frames, because the real time that the game counts means nothing here. Frozen moments are left out.
class CountedTime:
	extends TimeControl

	var _frames := 0

	func _process(_delta: float) -> void:
		_frames -= 1
		Engine.time_scale = _slow_scale if _frames > 0 else 1.0

	func freeze(_seconds: float) -> void:
		pass

	func slow(seconds: float, time_scale: float) -> void:
		_frames = roundi(seconds * 60.0)
		_slow_scale = time_scale


## No sound. Which of them play depends on real time, and each one played uses up some of the game's chance.
class NoVoices:
	extends VoiceLimiter

	func try_start(
		_id: StringName, _priority: Priority, _max_voices: int, _gap_msec: int, _now_msec: int
	) -> Voice:
		return null


## A danger it has noticed.
class Notice:
	var acts_at: float
	var is_minded: bool
	var looks_again_at: float
	var dashes: bool
	var waits: bool


var _profile: Profile
var _choices: Choices
var _eyes: Eyes
var _run: Run
var _session: RunSession
var _chance := RandomNumberGenerator.new()
var _notices: Dictionary[int, Notice] = {}
## In seconds of the player: slow motion gives it more time to think.
var _clock := 0.0
var _seconds := 0.0
var _ticks_until_thought := 0
var _target: Enemy
var _target_place := Vector2.INF
var _turns_at := INF
var _aim_error := 0.0
var _paused_until := 0.0
var _heading := Vector2.ZERO
var _side := 1.0
var _tapped: Array[String] = []
var _last_progress := 0.0
var _progress_mark := 0
var _riddle_since := INF
var _spent := 0
var _bought_hearts := 0
var _boons: Array[String] = []


func _ready() -> void:
	get_tree().process_frame.connect(func() -> void: _clock += 1.0 / 60.0)
	if not FileAccess.get_file_as_string("res://game/run/run.gd").contains("strengths"):
		print("NOTE the game does not give lasting candles to a run yet")
	for job in OS.get_environment("JOBS").split(" ", false):
		var parts := job.split(":")
		if parts.size() < 5:
			push_error("not a run: %s" % job)
			continue
		var chapter := int(parts[1]) - 1
		var level := int(parts[2])
		var store := FakeProgressStore.new()
		store.progress = _progress_for(OS.get_environment("GEAR"), StringName(parts[0]), chapter, level)
		var result := await _play(StringName(parts[0]), chapter, level, StringName(parts[3]), int(parts[4]), store)
		result.gear = OS.get_environment("GEAR")
		print("RUN ", JSON.stringify(result))
	var career := OS.get_environment("CAREER").split(":", false)
	if career.size() == 3:
		await _live(StringName(career[0]), int(career[1]), int(career[2]), [])
	elif career.size() == 5:
		await _live(StringName(career[0]), int(career[1]), int(career[2]), [int(career[3]) - 1, int(career[4])])
	get_tree().quit()


# A career


## Run after run with the same progress, which lives only in memory. With a place it comes there for the first
## time, with what it would have by then, and tries until it wins.
func _live(player: StringName, first_seed: int, most_runs: int, stays_at: Array) -> void:
	var store := FakeProgressStore.new()
	if not stays_at.is_empty():
		store.progress = _progress_for("earned", player, stays_at[0], stays_at[1])
	var plans := Choices.new(Profile.of(player), first_seed)
	var sword := &"dawn"
	var tried: Array[StringName] = []
	var beaten := {}
	var defeats := {}
	var defeats_with_sword := 0
	for number in range(1, most_runs + 1):
		var places := []
		for i in ChapterCatalog.all().size():
			var chapter := ChapterCatalog.all()[i]
			if not store.progress.is_open(chapter):
				continue
			for level in range(1, store.progress.open_level(chapter) + 1):
				if level <= Difficulty.HIGHEST and not beaten.has([i, level]):
					places.append([i, level])
					break
		var place := plans.next_place(places, defeats) if stays_at.is_empty() else stays_at
		if place.is_empty():
			break
		var open: Array[StringName] = []
		for one in Run.SWORDS:
			if store.progress.is_unlocked(one.id):
				open.append(one.id)
		var next := plans.next_sword(open, tried, sword, defeats_with_sword)
		defeats_with_sword = defeats_with_sword if next == sword else 0
		sword = next
		if sword not in tried:
			tried.append(sword)
		var before := _opened(store.progress)
		var result := await _play(player, place[0], place[1], sword, first_seed * 1000 + number, store)
		var after := _opened(store.progress)
		if result.outcome == "won":
			beaten[place] = true
			defeats_with_sword = 0
		else:
			defeats[place] = defeats.get(place, 0) + 1
			defeats_with_sword += 1
		result.run = number
		result.opened = after.keys().filter(func(id: String) -> bool: return not before.has(id))
		result.lit = _light_candles(store.progress, plans)
		print("RUN ", JSON.stringify(result))
		if result.outcome == "won" and not stays_at.is_empty():
			break


## Spends the wax of its runs. Works with and without lasting candles.
func _light_candles(progress: Progress, plans: Choices) -> Array[String]:
	var lit: Array[String] = []
	const CATALOG := "res://core/domain/strengths/strength_catalog.gd"
	if not ResourceLoader.exists(CATALOG):
		return lit
	var strengths: Variant = progress.get("strengths")
	while true:
		var prices: Dictionary[StringName, int] = {}
		for strength: Variant in load(CATALOG).call("all"):
			prices[strength.id] = strengths.next_price_of(strength.id)
		var next := plans.next_candle(prices, strengths.steps, progress.get("wax"))
		if next.is_empty() or not progress.call("light", next):
			return lit
		lit.append(String(next))
	return lit


## Everything this progress has opened. Works with and without the rewards of single levels.
func _opened(progress: Progress) -> Dictionary:
	var opened := {}
	for goal in GoalCatalog.all():
		if progress.is_reached(goal):
			opened["%s (goal %s)" % [goal.unlocks, goal.id] if goal.unlocks else "goal %s" % goal.id] = true
	for chapter in ChapterCatalog.all():
		if progress.is_open(chapter):
			opened["chapter %s" % chapter.id] = true
		for level in range(2, progress.open_level(chapter) + 1):
			if level <= Difficulty.HIGHEST:
				opened["level %d of %s" % [level, chapter.id]] = true
	const REWARDS := "res://core/domain/level_rewards.gd"
	if ResourceLoader.exists(REWARDS) and progress.has_method("beaten_level"):
		for chapter in ChapterCatalog.all():
			for level in range(1, progress.call("beaten_level", chapter) + 1):
				opened["%s (reward %s %d)" % [load(REWARDS).call("of", chapter.id, level), chapter.id, level]] = true
	if progress.is_unlocked(&"antique_pistol") and Run.SWORDS.any(func(one: SwordResource) -> bool: return one.id == &"antique_pistol"):
		opened["antique_pistol (weapon)"] = true
	return opened


## same: everything is open and no lasting candle burns, wherever it plays. That compares places.
## earned: what this player would have by then. That tells how a place feels.
func _progress_for(gear: String, player: StringName, chapter: int, level: int) -> Progress:
	if gear != "same":
		return _usual_progress(player, chapter, level)
	var progress := Progress.complete()
	if progress.get("strengths"):
		progress.get("strengths").steps.clear()
	return progress


## Somebody who plays all chapters on one level before the next one: nothing is open in the very first run, later
## the general goals are reached, and those of a chapter once its second level is beaten.
func _usual_progress(player: StringName, chapter: int, level: int) -> Progress:
	var progress := Progress.new()
	if chapter == 0 and level == 1:
		return progress
	var chapters := ChapterCatalog.all()
	var wax := 0
	for i in chapters.size():
		for step in range(1, (level if i < chapter else level - 1) + 1):
			progress.beat_level(chapters[i], step)
			wax += (BOSS_WAX + chapters[i].budgets.size() + DEFEATS_BEFORE_A_VICTORY * ROOMS_BEFORE_A_DEFEAT) * step
	for goal in GoalCatalog.all():
		var home: Variant = goal.get("chapter")
		var is_general: bool = home == null or home == &""
		if is_general or progress.open_level(ChapterCatalog.find(home)) > 2:
			progress.advance(goal, goal.target)
	if progress.has_method("earn_wax"):
		progress.call("earn_wax", wax)
		_light_candles(progress, Choices.new(Profile.of(player), chapter * 10 + level))
	return progress


# One run


func _play(
	player: StringName, chapter: int, level: int, sword: StringName, run_seed: int, store: ProgressStore
) -> Dictionary:
	seed(run_seed)
	_chance.seed = run_seed
	_profile = Profile.of(player)
	_choices = Choices.new(_profile, run_seed)
	_eyes = Eyes.new()
	_forget()
	var began := Time.get_ticks_msec()
	Run._sword = Run.SWORDS[Run.SWORDS.find_custom(func(one: SwordResource) -> bool: return one.id == sword)]
	Run._chapter = ChapterCatalog.all()[chapter].id
	Run._level = level
	var diary := FakeRunDiary.new()
	_run = (load("res://game/run/run.tscn") as PackedScene).instantiate()
	_run.progress_store = store
	_run.run_diary = diary
	add_child(_run)
	var time := CountedTime.new()
	_run._time.process_mode = Node.PROCESS_MODE_DISABLED
	_run._time = time
	_run.add_child(time)
	for board in _run.find_children("*", "", true, false):
		if board is Soundboard:
			(board as Soundboard)._limiter = NoVoices.new()
	_session = _run._session
	_run._player._aims_with_mouse = false
	if OS.has_environment("TRACE"):
		_session.player_hurt.connect(_explain_hurt)
	var trouble := ""
	while _session.state != State.ENDED and trouble.is_empty():
		await _step()
		if _seconds - _last_progress > STUCK_SECONDS:
			trouble = "stuck: " + _describe()
		elif _seconds > LONGEST_RUN_SECONDS or Time.get_ticks_msec() - began > LONGEST_RUN_MSEC:
			trouble = "too long: " + _describe()
	_let_go()
	if diary.records.is_empty():
		_run._chronicler.leave()
	var result := {
		"player": player, "chapter": chapter + 1, "level": level, "sword": sword, "seed": run_seed,
		"outcome": "won" if _session.did_win else "died" if trouble.is_empty() else "trouble", "trouble": trouble,
		"died_in": "boss" if _session.is_boss_fight else str(_session.room_number), "layout": _session.layout,
		"slain_by": "", "rooms": [], "items": _session.inventory.items.map(func(item: Item) -> StringName: return item.id),
		"hearts": _session.hearts.current, "hearts_bought": _bought_hearts, "boons": _boons,
		"gold": _spent + _session.wallet.balance, "spent": _spent, "seconds": _seconds,
	}
	if not diary.records.is_empty():
		result.slain_by = diary.records[0].slain_by
		for room in diary.records[0].rooms:
			result.rooms.append({
				"number": room.number, "is_boss": room.is_boss, "seconds": room.seconds, "lost": room.hearts_lost})
	_run.queue_free()
	await _wait(5)
	return result


func _forget() -> void:
	_notices.clear()
	_tapped.clear()
	_boons = []
	_clock = 0.0
	_seconds = 0.0
	_ticks_until_thought = 0
	_target = null
	_target_place = Vector2.INF
	_turns_at = INF
	_aim_error = 0.0
	_paused_until = 0.0
	_heading = Vector2.ZERO
	_last_progress = 0.0
	_progress_mark = 0
	_riddle_since = INF
	_spent = 0
	_bought_hearts = 0


## Why a blow got through, for whoever tunes the bots.
func _explain_hurt(source: StringName, _hearts: int) -> void:
	var here := Ground.to_plane(_run._player.global_position)
	var why := "not seen"
	for danger in _eyes.look(_run):
		var notice: Notice = _notices.get(danger.key)
		if notice and danger.covers.call(here):
			why = "not minded" if not notice.is_minded else "too slow by %.2f" % (notice.acts_at - _clock) \
				if _clock < notice.acts_at else "knew it for %.2f" % (_clock - notice.acts_at)
			why += ", lasting" if danger.is_lasting else ""
	print("HURT %.1f s, room %d, by %s: %s, dash %.1f, %d enemies near" % [
		_seconds, _session.room_number, source, why, _run._player.dash_ratio, _count_within(here, 3.0)])


func _describe() -> String:
	var enemies := _run._enemies.values().map(func(enemy: Enemy) -> String:
		return "%s at %s" % [enemy.scene_file_path.get_file().get_basename(), Ground.to_plane(enemy.global_position).round()])
	return "state %s, room %d %s, knight at %s, enemies %s" % [
		State.keys()[_session.state], _session.room_number, _session.layout,
		Ground.to_plane(_run._player.global_position).round(), enemies.slice(0, 6)]


func _wait(ticks: int) -> void:
	for i in ticks:
		await get_tree().physics_frame
		_seconds += 1.0 / 60.0


func _step() -> void:
	if _run._story.is_telling:
		_let_go()
		await _wait(20)
		if _run._story.is_telling:
			_run._story._go_on.call()
		_last_progress = _seconds
		return
	if await _chose_boon():
		return
	match _session.state:
		State.FIGHTING:
			await _wait(1)
			if _session.state == State.FIGHTING:
				_fight()
		State.DOOR_OPEN:
			_let_go()
			await _wait(20)
			await _leave_room()
		State.SHOPPING:
			await _wait(25)
			await _shop()
		State.REWARD:
			await _wait(25)
			_run._reward_screen._cards.get_child(_choices.best_item(_session.reward.options, _owned())).pressed.emit()
			await _wait(25)
	if _session.state != State.FIGHTING:
		_last_progress = maxf(_last_progress, _seconds - STUCK_SECONDS / 2.0)


# Between the fights


func _owned() -> Array[StringName]:
	var owned: Array[StringName] = []
	owned.assign(_session.inventory.items.map(func(item: Item) -> StringName: return item.id))
	return owned


## Boons are read by name, so that this also plays a game without them.
func _chose_boon() -> bool:
	if not _session.get("offers_boon"):
		return false
	var options: Array = _session.get("boon_options")
	if options.is_empty():
		return false
	var index := _choices.best_boon(options, _session.get("boons").boons)
	_boons.append(String(options[index].id))
	var screen: Variant = _run.get("_boon_screen")
	if screen and screen.visible:
		await _wait(20)
		screen.hide()
		screen.chosen.emit(index)
	else:
		_session.call("choose_boon", index)
	await _wait(25)
	return true


func _shop() -> void:
	var screen := _run._shop_screen
	var shop := _session.shop
	if _choices.wants_heart_first(_session.hearts.current):
		_buy_heart(shop, screen)
	for attempt in 12:
		var offers := shop.offers.filter(func(offer: Shop.Offer) -> bool: return shop.can_buy(offer))
		var best := _choices.best_item(
			offers.map(func(offer: Shop.Offer) -> Item: return offer.item), _owned(), Choices.LEAST_WORTH)
		if best >= 0:
			_pay(screen._offer_cards[offers[best]])
		elif shop.can_reroll() and _choices.rerolls(shop.reroll_price, _session.wallet.balance):
			_pay(screen._reroll)
		else:
			break
	# What is left buys health: there is always a fight ahead.
	while shop.can_buy_heart() and _buy_heart(shop, screen):
		pass
	await _wait(5)
	var goes_hard := _session.offers_hard_door and _choices.takes_hard_door(_session.hearts.current)
	(screen._leave_hard if goes_hard else screen._leave).pressed.emit()
	await _wait(25)


func _buy_heart(shop: Shop, screen: ShopScreen) -> bool:
	if not shop.can_buy_heart():
		return false
	_pay(screen._heart_card)
	_bought_hearts += 1
	return true


func _pay(button: Button) -> void:
	var gold := _session.wallet.balance
	button.pressed.emit()
	_spent += gold - _session.wallet.balance


## Walks nowhere: the way to a chest and to the door only takes time.
func _leave_room() -> void:
	if _session.offers_chest and _choices.opens_chest(_session.hearts.current):
		_run._player.place_at(_run._room.chest_place() + Vector3(1.1, 0.0, 1.1))
		await _wait(roundi(CursedChest.HOLD_SECONDS * 60.0) + 15)
	var goes_hard := _session.offers_hard_door and _choices.takes_hard_door(_session.hearts.current)
	var x := 5.0 if goes_hard else 0.0
	_run._player.place_at(Vector3(x, 0.0, 3.0 - _run._room.size.y / 2.0))
	for i in 300:
		if _session.state != State.DOOR_OPEN or _run._story.is_telling:
			break
		if _session.get("offers_boon"):
			_let_go()
			return
		_steer(MOVE, Vector2(x - _run._player.global_position.x, -1.0))
		await _wait(1)
	_let_go()


# The fight


func _fight() -> void:
	for action in _tapped:
		Input.action_release(action)
	_tapped.clear()
	_watch_progress()
	_ticks_until_thought -= 1
	if _ticks_until_thought > 0:
		return
	_ticks_until_thought = THINK_TICKS
	var here := Ground.to_plane(_run._player.global_position)
	var known := _known_dangers()
	if _escapes(here, known):
		return
	if _clock < _paused_until:
		_steer(MOVE, Vector2.ZERO)
		return
	if _chance.randf() < _profile.pauses_per_minute / 60.0 * THINK_TICKS / 60.0:
		_paused_until = _clock + _profile.pause_seconds * _chance.randf_range(0.5, 1.5)
	var target := _nearest_dark_candle() if _is_solving() else _follow_target()
	if target == Vector2.INF:
		_press("slash", false)
		_steer(MOVE, _best_way(here, -here * 0.2, known))
		return
	_aim_at(target)
	_strike(target, known)
	_steer(MOVE, _best_way(here, _wanted_way(target), known))


## Damage counts, too: a boss takes long.
func _watch_progress() -> void:
	var mark := _session.total_score + _run._enemies.size() * 7 + _session.hearts.current * 13
	if _session.fight.boss:
		mark += roundi(_session.fight.boss.health_ratio * 100000.0)
	if mark != _progress_mark:
		_progress_mark = mark
		_last_progress = _seconds


func _known_dangers() -> Array:
	var seen := _eyes.look(_run)
	var still: Dictionary[int, Notice] = {}
	var known := []
	var crowd := _count_within(Ground.to_plane(_run._player.global_position), CROWD_RADIUS + 1.0)
	for danger in seen:
		var notice: Notice = _notices.get(danger.key)
		if notice == null or not notice.is_minded and _clock >= notice.looks_again_at:
			notice = _notice(crowd, _notices.has(danger.key - 1) or danger.is_expected,
				danger.is_part_of_room or danger.is_expected)
		still[danger.key] = notice
		if notice.is_minded and _clock >= notice.acts_at:
			known.append(danger)
	_notices = still
	return known


func _notice(crowd: int, is_follow_up: bool, is_foretold: bool) -> Notice:
	var notice := Notice.new()
	var reaction := maxf(0.12, _chance.randfn(_profile.reaction_seconds, _profile.reaction_spread))
	if is_follow_up:
		reaction *= FOLLOW_UP_SHARE
	if _chance.randf() < _profile.greed:
		reaction += MORE_GREED_SECONDS
	notice.acts_at = _clock + reaction
	notice.looks_again_at = _clock + SECOND_LOOK_SECONDS
	var share := _profile.dodge_share * maxf(0.0, 1.0 - _profile.crowd_blindness * crowd)
	# Everybody has seen the grate long before it glows, and the archer aim before it shoots.
	notice.is_minded = _chance.randf() < (sqrt(share) if is_foretold else share)
	notice.dashes = _chance.randf() < _profile.dash_habit
	notice.waits = _chance.randf() < _profile.nerve
	return notice


## Gets out of what is about to strike this place. Returns whether that is all it does now.
func _escapes(here: Vector2, known: Array) -> bool:
	var soonest: Eyes.Danger = null
	for danger: Eyes.Danger in known:
		if danger.covers.call(here) and (soonest == null or danger.seconds_left < soonest.seconds_left):
			soonest = danger
	if soonest == null:
		return false
	_ticks_until_thought = 2
	var notice := _notices[soonest.key]
	var can_dash := _run._player.dash_ratio >= 1.0
	var left := 0.0 if soonest.is_lasting else soonest.seconds_left
	if notice.waits and can_dash and left > LAST_MOMENT:
		_ticks_until_thought = 1
		return false
	# Every blow slows it down, so it stops striking to get away.
	_press("slash", false)
	var way := _way_out(here, known)
	var walk_seconds := way.length() / Player.SPEED + THINK_TICKS / 60.0
	if can_dash and (walk_seconds > left or notice.dashes or notice.waits):
		_steer(MOVE, _dash_way(here, known))
		_tap("dash")
		return true
	_heading = way.normalized()
	_steer(MOVE, way)
	return true


## The shortest way to a place that nothing is about to strike.
func _way_out(here: Vector2, known: Array) -> Vector2:
	var fallback := Vector2.RIGHT
	for distance: float in [0.5, 1.0, 1.6, 2.4, 3.4, 4.6]:
		var best := Vector2.ZERO
		var least := INF
		for i in DIRECTIONS:
			var way := Vector2.from_angle(TAU * i / DIRECTIONS) * distance
			var place := here + way
			if _is_struck(place, known) or _off_floor(place) > 0.35:
				continue
			var crowd := _count_within(place, 1.5) - way.normalized().dot(_heading) * 0.5
			if crowd < least:
				least = crowd
				best = way
		if best != Vector2.ZERO:
			return best
		fallback = Vector2.from_angle(TAU * _chance.randf())
	return fallback


func _dash_way(here: Vector2, known: Array) -> Vector2:
	var best := Vector2.RIGHT
	var most := -INF
	for i in DIRECTIONS:
		var way := Vector2.from_angle(TAU * i / DIRECTIONS)
		var place := here + way * DASH_LENGTH
		var score := -2.0 * _off_floor(place) - _count_within(place, 2.0) * _profile.caution * 0.6
		score -= 12.0 if _is_struck(place, known) else 0.0
		if score > most:
			most = score
			best = way
	return best


## Where it would like to go if nothing were in the way.
func _wanted_way(target: Vector2) -> Vector2:
	var stand := clampf(_run._sword.reach * _profile.distance_share, NEAREST_STAND, FARTHEST_STAND)
	if _session.get("is_reloading"):
		stand += 2.0 * _profile.distance_share
	if _is_solving() or _seconds - _last_progress > IMPATIENT_SECONDS:
		stand = 1.2
	if target.length() > stand + 0.3:
		return _way_around(target).normalized()
	if target.length() < stand - 0.6:
		return -target.normalized()
	if _chance.randf() < 0.03:
		_side = -_side
	return target.normalized().orthogonal() * _side * 0.4


## The best step from here, out of the crowd and around everything it knows to be dangerous.
func _best_way(here: Vector2, wanted: Vector2, known: Array) -> Vector2:
	var best := Vector2.ZERO
	var most := -INF
	for i in DIRECTIONS + 1:
		var way := Vector2.ZERO if i == DIRECTIONS else Vector2.from_angle(TAU * i / DIRECTIONS)
		var place := here + way * STEP
		var score := way.dot(wanted) + way.dot(_heading) * 0.2
		for share: float in [0.3, 0.6, 1.0]:
			if _is_struck(here + way * STEP * share, known):
				score -= 8.0
				break
		score -= 3.0 * _off_floor(place)
		score -= 0.5 if _is_struck(place, _eyes.asleep) else 0.0
		score -= _press_of(place) * _profile.caution * 0.35
		if score > most:
			most = score
			best = way
	_heading = best
	return best


func _is_struck(place: Vector2, known: Array) -> bool:
	return known.any(func(danger: Eyes.Danger) -> bool: return danger.covers.call(place))


func _off_floor(place: Vector2) -> float:
	var nearest := NavigationServer3D.map_get_closest_point(
		_run.get_world_3d().navigation_map, Ground.to_world(place))
	return Ground.to_plane(nearest).distance_to(place)


func _count_within(place: Vector2, radius: float) -> int:
	var count := 0
	for enemy: Enemy in _run._enemies.values():
		if Ground.to_plane(enemy.global_position).distance_squared_to(place) <= radius * radius:
			count += 1
	return count


func _press_of(place: Vector2) -> float:
	var sum := 0.0
	for enemy: Enemy in _run._enemies.values():
		sum += maxf(0.0, 1.0 - Ground.to_plane(enemy.global_position).distance_to(place) / CROWD_RADIUS)
	return sum


## Follows the paths of the room, so that a pillar in between does not stop it for good.
func _way_around(target: Vector2) -> Vector2:
	var from := _run._player.global_position
	var path := NavigationServer3D.map_get_path(
		_run.get_world_3d().navigation_map, from, from + Ground.to_world(target), true)
	for point in path:
		var step := Ground.to_plane(point - from)
		if step.length() > 0.5:
			return step
	return target


## Seen from the knight. It takes a moment to turn to somebody else; until then it strikes where the last one was.
func _follow_target() -> Vector2:
	var wanted := _pick_target()
	var here := Ground.to_plane(_run._player.global_position)
	if wanted != _target and is_instance_valid(wanted):
		if _turns_at == INF:
			_turns_at = _clock + maxf(0.08, _chance.randfn(_profile.reaction_seconds, _profile.reaction_spread))
		if _clock >= _turns_at:
			_target = wanted
			_turns_at = INF
	else:
		_turns_at = INF
	if is_instance_valid(_target) and _target.is_inside_tree():
		_target_place = Ground.to_plane(_target.global_position)
	return Vector2.INF if wanted == null or _target_place == Vector2.INF else _target_place - here


## Somebody close comes first; who knows the game goes for those who strike from afar.
func _pick_target() -> Enemy:
	var best: Enemy = null
	var least := INF
	for enemy: Enemy in _run._enemies.values():
		var offset := Ground.to_plane(enemy.global_position - _run._player.global_position)
		var cost := offset.length()
		if _profile.taste != Profile.Taste.ANYTHING:
			cost -= 2.0 if enemy is RangedEnemy or enemy is Bomber else 0.0
			cost += 4.0 if enemy is Mirage and (enemy as Mirage).is_seen_through else 0.0
		if cost < least:
			least = cost
			best = enemy
	return best


## Whether it has understood that a boss drinks light, and candles are what counts now.
func _is_solving() -> bool:
	var boss := _session.fight.boss
	if boss == null or boss.swallowed == null or not boss.swallowed.protects:
		_riddle_since = INF
		return false
	_riddle_since = minf(_riddle_since, _clock)
	return _clock - _riddle_since >= _profile.riddle_seconds and _nearest_dark_candle() != Vector2.INF


func _nearest_dark_candle() -> Vector2:
	var nearest := Vector2.INF
	for stand in _run._room.candelabra():
		var offset := Ground.to_plane(stand.global_position - _run._player.global_position)
		if not stand.is_lit and offset.length() < nearest.length():
			nearest = offset
	return nearest


func _aim_at(target: Vector2) -> void:
	_aim_error = lerpf(_aim_error, _chance.randfn(0.0, _profile.aim_error_degrees * 1.8), 0.3)
	_steer(AIM, target.rotated(deg_to_rad(_aim_error)))


func _strike(target: Vector2, known: Array) -> void:
	var distance := target.length()
	var reach := _run._sword.reach
	var here := Ground.to_plane(_run._player.global_position)
	# A blow takes a step ahead. Who knows the game does not let it lead into a trap.
	var leads_astray := _profile.taste != Profile.Taste.ANYTHING \
		and _is_struck(here + target.normalized() * Player.LEAP_AHEAD, known)
	_press("slash", distance <= reach + 0.8 and not leads_astray)
	var will := _profile.move_will * THINK_TICKS / 60.0
	var is_boss := _session.is_boss_fight
	if _session.second_move and _session.second_move_ratio >= 1.0 \
			and distance <= _session.second_move.reach and _is_throw_worth_it(here) and _chance.randf() < will:
		_tap("throw")
	if _session.is_special_ready and _chance.randf() < will:
		var special_reach: float = minf(_run._sword.special_reach, 9.0)
		var is_worth := _count_within(here, special_reach) >= _profile.worthy_crowd + 2
		if is_worth or is_boss and distance <= special_reach or _session.hearts.current <= 1:
			_tap("special")
	if _count_within(here, 1.8) >= 4 and _run._player.dash_ratio >= 1.0 and _chance.randf() < _profile.dash_habit * 0.3:
		_steer(MOVE, _dash_way(here, []))
		_tap("dash")


## The pistol scatters its whole drum, and with it the last shot, which alone breaks a shield.
func _is_throw_worth_it(here: Vector2) -> bool:
	if _session.shots == 0:
		return true
	var is_blocked := _session.fight._enemies.values().any(
		func(enemy: ArenaSession.Combatant) -> bool: return enemy.shield and enemy.shield.is_intact)
	return not is_blocked and _count_within(here, 5.0) >= 3


# The hands


func _tap(action: String) -> void:
	Input.action_press(action)
	_tapped.append(action)


func _press(action: String, is_pressed: bool) -> void:
	if is_pressed and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not is_pressed and Input.is_action_pressed(action):
		Input.action_release(action)


func _let_go() -> void:
	for action: String in ["slash", "dash", "throw", "special"] + AIM + MOVE + _tapped:
		Input.action_release(action)
	_tapped.clear()


## The camera looks at the room from a corner, so the ground is turned against the screen.
func _steer(actions: Array[String], direction: Vector2) -> void:
	var stick := direction.normalized().rotated(deg_to_rad(45.0))
	var strengths := [-stick.x, stick.x, -stick.y, stick.y]
	for i in 4:
		if strengths[i] > 0.0:
			Input.action_press(actions[i], strengths[i])
		else:
			Input.action_release(actions[i])
