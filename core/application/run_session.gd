class_name RunSession
extends RefCounted
## One run, from the first room to death or the fall of the boss.

signal enemies_slain(count: int, cause: Cause)
signal room_survived
## A critical swing has struck somebody.
signal critical_landed
signal boss_met
## Everything that one blow has done.
signal report_settled(report: StrikeReport)
## An owned item or a boon has just done what it is there for.
signal power_worked(power_id: StringName)
## The drum is empty, and full again after this time.
signal reload_started(seconds: float)
signal reloaded
## The knight may dash again at once.
signal dash_returned
## Tells who or what did it. A blocked blow hurts nobody.
signal player_hurt(source: StringName, hearts: int)
## By death or by victory.
## The candle that burns for the first death has gone out.
signal player_returned
signal ended

## What the player used to slay.
enum Cause { SWORD, SPECIAL, TRAP, OTHER }
enum State { FIGHTING, DOOR_OPEN, SHOPPING, REWARD, ENDED }

const SHOP_PRICE_FACTORS: Array[float] = [1.0, 1.5]
const HARD_BUDGET_FACTOR := 1.5
## The share of enemies a curse adds on top.
const CURSE_BUDGET_SHARE := 0.5
## Low enough that traps alone do not empty a room.
const HAZARD_DAMAGE := 5
const BOMBER_DAMAGE := 10
## Whoever has no more health than this belongs to the crowd that falls at once.
const ONE_BLOW := 10
const LIBRARIAN_DAMAGE := 20
const TRAP_MASTER_FACTOR := 3
const TRAIL_DAMAGE := 8
const LAST_BREATH_POWER := 2.0
const HEAVY_HIT_HEARTS := 2
## The boss calls this many at once, as long as no more than the limit are alive.
const GUARDS := 6
const MOST_GUARDS := 10
const WIND_BOOTS_COOLDOWN_SECONDS := 1.0
## For an enemy that is thrown against a wall or another one.
const CRASH_DAMAGE := 6
## How much sooner the second move returns to whoever writes with the quill.
const QUILL_SPEED := 1.0 / 0.65
const FANG_POWER := 1.5
const FANG_BLOWS := 3
## One second move of so many is free with the twin shadow.
const TWIN_SHADOW_ROUND := 3
const KINGS_SEAL_FACTOR := 0.8

var state: State:
	get:
		return _state

var did_win: bool:
	get:
		return _did_win

## The room being played, or the last one played while shopping and after the end.
var room_number: int:
	get:
		return _room.number

var layout: StringName:
	get:
		return _room.layout

var is_boss_fight: bool:
	get:
		return _room.kind == RunRoute.Kind.BOSS

var room_budget: int:
	get:
		return _room_budget

## Whether the way on, through a door or out of a shop, has a harder and rewarding one beside it.
var offers_hard_door: bool:
	get:
		return (
			_state in [State.DOOR_OPEN, State.SHOPPING]
			and _route.steps[_step_index + 1].has_hard_version
		)

## Whether a cursed chest waits in this room.
var offers_chest: bool:
	get:
		return (
			_state == State.DOOR_OPEN
			and room_number in RunRoute.ROOMS_WITH_CHEST
			and not _is_next_room_cursed
		)

## Whether a boon waits to be chosen in this room. Whoever leaves without it does not get it later.
var offers_boon: bool:
	get:
		return _state == State.DOOR_OPEN and not boon_options.is_empty()

var is_room_cursed: bool:
	get:
		return _is_room_cursed

var total_score: int:
	get:
		return fight.total_score

var is_special_ready: bool:
	get:
		return _charge.is_ready

var special_ratio: float:
	get:
		return _charge.ratio

## Null when this weapon has none.
var second_move: SecondMove:
	get:
		return _sword.second_move

## How far the second move has returned.
var second_move_ratio: float:
	get:
		if _sword.has_to_be_loaded:
			return fight.load_ratio
		return _second.ratio if _second else 0.0

## How many shots the weapon holds. Zero for one that never has to be loaded.
var shots: int:
	get:
		return _sword.series_length if _sword.has_to_be_loaded else 0

var shots_left: int:
	get:
		return fight.shots_left

var is_reloading: bool:
	get:
		return fight.is_reloading

var pulls_before_special: bool:
	get:
		return inventory.has(ItemCatalog.BLACK_HOLE)

var has_light_trail: bool:
	get:
		return inventory.has(ItemCatalog.LIGHT_TRAIL)

var dash_cooldown_seconds: float:
	get:
		var seconds := Dash.DEFAULT_COOLDOWN_SECONDS
		if inventory.has(ItemCatalog.WIND_BOOTS):
			seconds = WIND_BOOTS_COOLDOWN_SECONDS
		return seconds * _strengths.cooldown_factor

## Whether the path of a dash harms anybody at all.
var does_dash_strike: bool:
	get:
		return has_light_trail or boons.on(Boon.Move.DASH) != null

## Whether the next blow is a mighty one, earned by a dash at the last moment.
var is_counter_ready: bool:
	get:
		return _counter.is_ready

## How far this room is won, from 0 to 1.
var room_progress: float:
	get:
		if _state != State.FIGHTING:
			return 1.0
		if is_boss_fight:
			return 1.0 - fight.boss.health_ratio if fight.boss else 0.0
		if course:
			return course.share_passed
		return _waves.cleared_share

## How much more items cost than in the first chapter on its first level, before the second shop.
var item_price_factor: float:
	get:
		return chapter.price_factor * difficulty.budget_factor_in(chapter) * _shop_discount()

var chapter: Chapter
var difficulty: Difficulty
var hearts: Hearts
var wallet := Wallet.new()
var inventory := Inventory.new()
var boons := BoonSet.new()
## Empty when there is nothing to choose.
var boon_options: Array[Boon] = []
var fight: ArenaSession
## What is taught in the prologue. Null in every other chapter.
var course: LessonCourse
## The shop being visited. Null until the first visit.
var shop: Shop
## The reward being chosen. Null until a hard room is beaten.
var reward: Reward

var _sword: Sword
var _walls: WallProbe
var _charge := SpecialCharge.new()
var _counter := CounterBlow.new()
var _shadow_step := ShadowStep.new()
var _second: Cooldown
var _second_moves := 0
var _fang_blows := 0
var _strengths := Strengths.new()
var _can_return := false
var _random: RandomSource
## Everything shops and rewards may offer.
var _items: Array[Item]
## Everything the candle maker may give.
var _open_boons: Array[Boon]
var _route: RunRoute
var _step_index := -1
var _room: RunRoute.Step
var _room_budget: int
var _is_room_hard := false
var _is_next_room_cursed := false
var _is_room_cursed := false
## Until the first blow of a cursed room has landed.
var _is_blow_cursed := false
var _waves: WaveDirector
var _state := State.FIGHTING
var _did_win := false


## Fortune decides which swings are critical, apart from the chance that builds rooms and shops.
## Without it none ever is, and none is in the prologue.
func _init(
	sword: Sword, walls: WallProbe, random: RandomSource, items: Array[Item] = ItemCatalog.all(),
	p_chapter: Chapter = ChapterCatalog.first(), p_difficulty := Difficulty.at(1),
	fortune: RandomSource = null, p_boons: Array[Boon] = BoonCatalog.all(),
	p_strengths := Strengths.new()
) -> void:
	chapter = p_chapter
	difficulty = p_difficulty
	hearts = Hearts.new(difficulty.hearts)
	if not chapter.lessons.is_empty():
		_teach()
	_items = items
	_open_boons = p_boons
	_sword = sword
	if sword.second_move:
		_second = Cooldown.new(sword.second_move.cooldown_seconds)
	_walls = walls
	_random = random
	inventory.item_added.connect(_on_item_added)
	_route = RunRoute.new(random, chapter)
	var critical := CriticalLight.new(inventory, fortune) if fortune and not course else null
	fight = ArenaSession.new(sword, inventory, walls, critical, boons)
	if course == null:
		_strengthen(p_strengths)
	_advance()


## Returns the kinds of enemies that come out now.
func tick(delta: float) -> Array[StringName]:
	var is_fighting := _state == State.FIGHTING
	_tick_weapon(delta, is_fighting)
	_counter.tick(delta)
	_shadow_step.tick(delta)
	if not is_fighting:
		return []
	# Whatever becomes of the light, the lesson about it can be passed.
	if course and course.awaits(Lesson.Deed.SPECIAL):
		_charge.fill()
	return _waves.tick(delta, fight.count_alive())


## A second move and an empty drum return at the same speed.
func _tick_weapon(delta: float, is_fighting: bool) -> void:
	var quill := QUILL_SPEED if inventory.has(ItemCatalog.SCRIBE_QUILL) else 1.0
	var speed := quill / _strengths.cooldown_factor
	if _second:
		_second.tick(delta * speed)
	var was_reloading := is_reloading
	fight.tick(delta, is_fighting, speed)
	if is_reloading and not was_reloading:
		reload_started.emit(_sword.reload_seconds / speed)
	elif was_reloading and not is_reloading:
		reloaded.emit()


func _load_at_once() -> void:
	var was_reloading := is_reloading
	fight.refill_drum()
	if was_reloading:
		reloaded.emit()


func add_enemy(id: int, kind: StringName) -> void:
	var known := EnemyCatalog.find(kind)
	fight.add_enemy(id, known, _endurance_of(known))


## One blow for one of the crowd, wherever it comes from.
func _endurance_of(kind: EnemyKind) -> float:
	if kind.is_boss:
		return difficulty.boss_health_factor
	return chapter.endurance if kind.health > ONE_BLOW else 1.0


func strike(swing: Swing, targets: Array[ArenaSession.Target]) -> StrikeReport:
	var is_special := swing.kind == Swing.Kind.SPECIAL
	if fight.boss and fight.boss.swallowed:
		fight.boss.swallowed.strike(swing)
	var report := _settle(
		fight.strike(swing, targets, _beam_power()), Cause.SPECIAL if is_special else Cause.SWORD)
	if not report.hits.is_empty():
		_counter.spend()
		_wear_down_fang()
	if report.is_critical:
		critical_landed.emit()
	if not report.hits.is_empty() and _is_last_breath():
		_tell_worked(ItemCatalog.LAST_BREATH)
	if PowersAtWork.is_reflected(swing):
		_tell_worked(ItemCatalog.MIRROR_SHARD)
	if is_special:
		_crown_special(report)
	else:
		_fill_special(report)
	if report.beam_kill_count > 0:
		_step_out_of_shadow()
	if swing.is_finisher and swing.kind == Swing.Kind.SLASH:
		_tell(Lesson.Deed.FINISHER)
	return report


## Returns null until enough enemies have been slain.
func try_special(origin: Vector2, direction: Vector2) -> Swing:
	if not _charge.try_spend():
		return null
	_tell(Lesson.Deed.SPECIAL)
	_tell_worked(ItemCatalog.BLACK_HOLE)
	return Swing.special(_sword.special, origin, direction)


## Returns null while the second move has not returned, or when the weapon has none.
func try_second_move(origin: Vector2, direction: Vector2) -> SecondStrike:
	if _state != State.FIGHTING or second_move == null:
		return null
	var shots_scattered := fight.empty_drum()
	if shots_scattered == 0 and (_sword.has_to_be_loaded or not _second.try_spend()):
		return null
	_tell(Lesson.Deed.SECOND_MOVE)
	_count_second_move()
	return SecondStrike.new(second_move, origin, direction, _walls, shots_scattered)


## What the fires on enemies do in this time.
func burn(delta: float, targets: Array[ArenaSession.Target]) -> StrikeReport:
	if _state != State.FIGHTING:
		return StrikeReport.new()
	return _settle_with_charge(fight.burn(delta, targets))


## The repetition a finisher leaves behind. Null when there is none.
func echo_of(swing: Swing) -> Swing:
	var is_real_finisher := swing.is_finisher and swing.kind == Swing.Kind.SLASH
	if not is_real_finisher or not inventory.has(ItemCatalog.ECHO):
		return null
	_tell_worked(ItemCatalog.ECHO)
	return swing.echoed()


func hazard_struck(enemy_ids: Array[int]) -> StrikeReport:
	var factor := TRAP_MASTER_FACTOR if inventory.has(ItemCatalog.TRAP_MASTER) else 1
	return _settle_with_charge(
		fight.damage_enemies(enemy_ids, HAZARD_DAMAGE * factor), Cause.TRAP)


func bomber_struck(enemy_ids: Array[int]) -> StrikeReport:
	return _settle_with_charge(fight.damage_enemies(enemy_ids, BOMBER_DAMAGE))


## Thrown back, it has met a wall or another enemy.
func crash_struck(enemy_id: int) -> StrikeReport:
	return _settle_with_charge(fight.damage_enemies([enemy_id], CRASH_DAMAGE))


## Thrown back, it has gone over a broken edge.
func fell(enemy_id: int) -> StrikeReport:
	return _settle_with_charge(fight.drop(enemy_id))


## Nobody threw it: it could not stop before the edge.
func ran_over(enemy_id: int) -> StrikeReport:
	return _settle_with_charge(fight.drop(enemy_id, false))


## The blind librarian strikes whatever stands where it heard something.
func librarian_struck(enemy_ids: Array[int]) -> StrikeReport:
	return _settle_with_charge(fight.damage_enemies(enemy_ids, LIBRARIAN_DAMAGE))


## The boss drinks the light of these candles. From now on every blow may take some of it back.
func swallow_light(candles: DarkCandles) -> void:
	fight.boss.swallowed = SwallowedLight.new(candles)


## Something keeps the boss from defending itself for a while.
func open_boss(seconds: float) -> void:
	fight.boss.open_seconds = seconds


## A blow sent a guard flying from here. It breaks the boss's light if it meets him.
func hurl_guard(from: Vector2, direction: Vector2, boss_place: Vector2) -> void:
	var shield := fight.boss.light_shield
	if shield and LightShield.is_met(from, direction, boss_place):
		shield.shatter()


## The light the boss pulled out of the knight comes home, and more than there was.
func light_flows_back() -> void:
	_charge.fill()


## The path of a dash. Harmless without the light trail and without a boon on the dash.
func path_struck(enemy_ids: Array[int], targets: Array[ArenaSession.Target] = []) -> StrikeReport:
	var report := fight.pass_through(enemy_ids, targets, TRAIL_DAMAGE if has_light_trail else 0)
	return _settle_with_charge(report)


func dash_began() -> void:
	fight.dash_began()
	_shadow_step.dash_began()
	_tell(Lesson.Deed.DASH)


## A blow was escaped at the very last moment.
## Still snow slows whoever stands around. The report tells who that is.
func dodge_perfectly(
	place := Vector2.ZERO, targets: Array[ArenaSession.Target] = []
) -> StrikeReport:
	_counter.earn()
	if inventory.has(ItemCatalog.WOLF_FANG):
		_fang_blows = FANG_BLOWS
	_charge.add_dodge()
	_load_at_once()
	if not boons.has(BoonCatalog.STILL_SNOW):
		return StrikeReport.new()
	var report := fight.slow_around(place, BoonCatalog.STILL_SNOW_REACH, targets)
	if not report.slowed.is_empty():
		power_worked.emit(BoonCatalog.STILL_SNOW)
	return report


## An enemy that destroys itself is gone, but nobody is paid for it.
func enemy_expired(id: int) -> void:
	if fight.remove_enemy(id):
		_count_deaths(1)


## The images that stand around it from now on. They are not part of a wave, so nobody has to dispel them.
func split(enemy_id: int) -> Array[StringName]:
	var kind := fight.kind_of(enemy_id)
	var images: Array[StringName] = []
	images.resize(kind.images)
	images.fill(kind.image)
	return images


## Those a boss brings to its side now.
func call_guards() -> Array[StringName]:
	var alive: int = fight.count_alive().get(chapter.crowd, 0)
	var guards: Array[StringName] = []
	guards.resize(clampi(MOST_GUARDS - alive, 0, GUARDS))
	guards.fill(chapter.crowd)
	return guards


func player_was_hit(is_heavy: bool = false, source := &"") -> Hearts.Outcome:
	var harm := HEAVY_HIT_HEARTS if is_heavy or _is_blow_cursed else 1
	var lost := mini(harm, hearts.current)
	var outcome := hearts.take_hit(harm)
	if outcome == Hearts.Outcome.BLOCKED:
		_tell_worked(ItemCatalog.WARD_SEAL)
	else:
		_is_blow_cursed = false
		fight.break_combo()
		player_hurt.emit(source, lost)
	if outcome == Hearts.Outcome.DIED and _can_return:
		_can_return = false
		hearts.heal(Strengths.HEARTS_ON_RETURN)
		player_returned.emit()
		return Hearts.Outcome.HURT
	if outcome == Hearts.Outcome.DIED:
		_state = State.ENDED
		ended.emit()
	return outcome


func enter_door(is_hard: bool = false) -> void:
	if _state != State.DOOR_OPEN:
		return
	if _is_room_hard:
		_is_room_hard = false
		reward = Reward.new(wallet, inventory, _random, _items)
		_state = State.REWARD
		return
	_is_room_hard = is_hard and offers_hard_door
	_advance()


## Takes what the chest holds and curses the next room.
## Returns null when it holds gold, because no item is left to give.
func open_chest() -> Item:
	if not offers_chest:
		return null
	_is_next_room_cursed = true
	var found := ItemCatalog.pick_unowned(_items, inventory, 1, _random)
	if found.is_empty():
		wallet.earn(Reward.CONSOLATION_POINTS)
		return null
	inventory.add(found[0])
	return found[0]


func choose_boon(index: int) -> void:
	if offers_boon:
		boons.add(boon_options[index])
		boon_options = []


func choose_reward(index: int) -> void:
	if _state == State.REWARD:
		reward.choose(index)
		_advance()


func leave_shop(is_hard: bool = false) -> void:
	if _state == State.SHOPPING:
		_is_room_hard = is_hard and offers_hard_door
		_advance()


## For trying out the boss without playing the rooms before it.
func skip_to_boss() -> void:
	_step_index = _route.steps.size() - 2
	_advance()


func _settle_with_charge(report: StrikeReport, cause := Cause.OTHER) -> StrikeReport:
	_fill_special(report)
	return _settle(report, cause)


func _fill_special(report: StrikeReport) -> void:
	_charge.add_rooms(report.slain_cost / _room_budget)


func _beam_power() -> float:
	var power := _strengths.beam_power
	if _is_last_breath():
		power *= LAST_BREATH_POWER
	if _fang_blows > 0:
		power *= FANG_POWER
	return power * CounterBlow.POWER if _counter.is_ready else power


func _strengthen(strengths: Strengths) -> void:
	_strengths = strengths
	for i in strengths.extra_hearts:
		hearts.raise_maximum()
	wallet.earn(strengths.gold)
	_charge.add_share(strengths.special_share)
	_can_return = strengths.returns_once


func _wear_down_fang() -> void:
	if _fang_blows > 0:
		_fang_blows -= 1
		_tell_worked(ItemCatalog.WOLF_FANG)


func _count_second_move() -> void:
	if not inventory.has(ItemCatalog.TWIN_SHADOW):
		return
	_second_moves = (_second_moves + 1) % TWIN_SHADOW_ROUND
	if _second_moves == 0:
		_second.finish()
		fight.refill_drum()
		_tell_worked(ItemCatalog.TWIN_SHADOW)


func _crown_special(report: StrikeReport) -> void:
	if boons.has(BoonCatalog.CROWN_LIGHT) and report.beam_kill_count >= BoonCatalog.CROWN_LIGHT_KILLS:
		_charge.add_crown_light()
		power_worked.emit(BoonCatalog.CROWN_LIGHT)


func _step_out_of_shadow() -> void:
	if boons.has(BoonCatalog.SHADOW_STEP) and _shadow_step.try_spend():
		power_worked.emit(BoonCatalog.SHADOW_STEP)
		dash_returned.emit()


func _shop_discount() -> float:
	return KINGS_SEAL_FACTOR if inventory.has(ItemCatalog.KINGS_SEAL) else 1.0


func _crown_slain_elites(report: StrikeReport) -> void:
	if not inventory.has(ItemCatalog.CRACKED_CROWN):
		return
	for hit in report.hits:
		if hit.was_elite:
			_charge.add_crown()
			_tell_worked(ItemCatalog.CRACKED_CROWN)


func _is_last_breath() -> bool:
	return hearts.current == 1 and inventory.has(ItemCatalog.LAST_BREATH)


func _tell_worked(item_id: StringName) -> void:
	if inventory.has(item_id):
		power_worked.emit(item_id)


func _on_item_added(item: Item) -> void:
	if item.id == ItemCatalog.GREEDY_LIGHT:
		hearts.lower_maximum()
	if item.id == ItemCatalog.GOLEM_HEART:
		hearts.raise_maximum()


func _settle(report: StrikeReport, cause := Cause.OTHER) -> StrikeReport:
	# There is nothing to buy in the prologue.
	if course == null:
		wallet.earn(report.gold)
	fight.settle_images(report)
	for item_id in PowersAtWork.in_report(report, cause == Cause.TRAP):
		_tell_worked(item_id)
	for boon_id in report.boons_at_work:
		power_worked.emit(boon_id)
	_crown_slain_elites(report)
	report_settled.emit(report)
	_waves.enemies_joined(report.awakened.size())
	if report.kill_count > 0:
		enemies_slain.emit(report.kill_count, cause)
	_count_deaths(report.kill_count)
	return report


func _count_deaths(count: int) -> void:
	for i in count:
		_waves.enemy_died()
		if course:
			course.tell(Lesson.Deed.SLAY)
			course.foe_died()
	if _state != State.FIGHTING:
		return
	if is_boss_fight:
		if fight.boss and fight.boss.health_ratio == 0.0:
			_did_win = true
			_state = State.ENDED
			ended.emit()
	elif course == null and _waves.is_cleared:
		_survive_room()


func _survive_room() -> void:
	_state = State.DOOR_OPEN
	if course == null and room_number in RunRoute.ROOMS_WITH_BOON:
		boon_options = BoonOffer.pick(_open_boons, boons, _random)
	room_survived.emit()


func _teach() -> void:
	course = LessonCourse.new(chapter.lessons)
	course.began.connect(_call_foes)
	course.passed.connect(_on_lesson_passed)
	hearts.return_when_lost = true


func _tell(deed: Lesson.Deed) -> void:
	if course:
		course.tell(deed)


func _call_foes(lesson: Lesson) -> void:
	_waves = WaveDirector.new([lesson.foes])


func _on_lesson_passed(_lesson: Lesson) -> void:
	if course.is_over:
		_survive_room()


func _advance() -> void:
	boon_options = []
	_step_index += 1
	var step := _route.steps[_step_index]
	match step.kind:
		RunRoute.Kind.SHOP:
			_open_shop(step)
		RunRoute.Kind.BOSS:
			_enter(step, [[chapter.boss]])
			boss_met.emit()
		RunRoute.Kind.ROOM:
			_enter_room(step)


func _open_shop(step: RunRoute.Step) -> void:
	var price_factor := SHOP_PRICE_FACTORS[step.number - 1] * item_price_factor
	shop = Shop.new(
		wallet, hearts, inventory, _random, price_factor, _items, difficulty.heart_price_factor * item_price_factor)
	_state = State.SHOPPING


func _enter_room(step: RunRoute.Step) -> void:
	_is_room_cursed = _is_next_room_cursed
	_is_blow_cursed = _is_room_cursed
	_is_next_room_cursed = false
	var factor := HARD_BUDGET_FACTOR if _is_room_hard else 1.0
	if _is_room_cursed:
		factor += CURSE_BUDGET_SHARE
	_room_budget = roundi(step.budget * factor * difficulty.budget_factor_in(chapter))
	if course:
		_enter(step, [course.current.foes])
		return
	var waves := WavePlanner.plan(
		_room_budget, step.wave_count, step.number, _random, chapter, difficulty)
	if _is_room_hard and chapter.lurker:
		waves[0].push_front(chapter.lurker)
	_enter(step, waves)


func _enter(step: RunRoute.Step, waves: Array[Array]) -> void:
	_room = step
	_waves = WaveDirector.new(waves, difficulty.next_wave_share)
	_state = State.FIGHTING
	fight.refill_drum()
	if inventory.grants_shield:
		hearts.raise_shield()
