class_name RunSession
extends RefCounted
## One run, from the first room to death or the fall of the boss.

signal enemies_slain(count: int, cause: Cause)
signal room_survived
## A critical swing has struck somebody.
signal critical_landed
signal boss_met
## An owned item has just done what it was bought for.
signal power_worked(item_id: StringName)
## Tells who or what did it. A blocked blow hurts nobody.
signal player_hurt(source: StringName, hearts: int)
## By death or by victory.
signal ended

## What the player used to slay.
enum Cause { SWORD, SPECIAL, TRAP, OTHER }
enum State { FIGHTING, DOOR_OPEN, SHOPPING, REWARD, LEARNING, ENDED }

const SHOP_PRICE_FACTORS: Array[float] = [1.0, 1.5]
const HARD_BUDGET_FACTOR := 1.5
## The share of enemies a curse adds on top.
const CURSE_BUDGET_SHARE := 0.5
## Low enough that traps alone do not empty a room.
const HAZARD_DAMAGE := 5
const BOMBER_DAMAGE := 10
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
		return _second.ratio if _second else 0.0

var pulls_before_special: bool:
	get:
		return inventory.has(ItemCatalog.BLACK_HOLE)

var has_light_trail: bool:
	get:
		return inventory.has(ItemCatalog.LIGHT_TRAIL)

var dash_cooldown_seconds: float:
	get:
		if inventory.has(ItemCatalog.WIND_BOOTS):
			return WIND_BOOTS_COOLDOWN_SECONDS
		return Dash.DEFAULT_COOLDOWN_SECONDS

## Whether the path of a dash sets enemies on fire.
var is_trail_burning: bool:
	get:
		return (
			has_light_trail
			and spells.spell != null
			and Reactions.exists(spells.spell.id, ItemCatalog.LIGHT_TRAIL)
		)

## Whether the next blow is a mighty one, earned by a dash at the last moment.
var is_counter_ready: bool:
	get:
		return _counter.is_ready

var spell_options: Array[Spell]:
	get:
		return Spell.all()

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
		return chapter.price_factor * difficulty.budget_factor

var chapter: Chapter
var difficulty: Difficulty
var hearts: Hearts
var wallet := Wallet.new()
var inventory := Inventory.new()
var spells := SpellSlot.new()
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
var _second: Cooldown
var _random: RandomSource
## Everything shops and rewards may offer.
var _items: Array[Item]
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
	fortune: RandomSource = null
) -> void:
	chapter = p_chapter
	difficulty = p_difficulty
	hearts = Hearts.new(difficulty.hearts)
	if not chapter.lessons.is_empty():
		_teach()
	_items = items
	_sword = sword
	if sword.second_move:
		_second = Cooldown.new(sword.second_move.cooldown_seconds)
	_walls = walls
	_random = random
	inventory.item_added.connect(_on_item_added)
	_route = RunRoute.new(random, chapter)
	var critical := CriticalLight.new(inventory, fortune) if fortune and not course else null
	fight = ArenaSession.new(sword, inventory, walls, critical)
	_advance()


## Returns the kinds of enemies that come out now.
func tick(delta: float) -> Array[StringName]:
	var is_fighting := _state == State.FIGHTING
	fight.tick(delta, is_fighting)
	spells.tick(delta)
	_counter.tick(delta)
	if _second:
		_second.tick(delta)
	if not is_fighting:
		return []
	# Whatever becomes of the light, the lesson about it can be passed.
	if course and course.awaits(Lesson.Deed.SPECIAL):
		_charge.fill()
	return _waves.tick(delta, fight.count_alive())


func add_enemy(id: int, kind: StringName) -> void:
	var known := EnemyCatalog.find(kind)
	fight.add_enemy(id, known, difficulty.boss_health_factor if known.is_boss else 1.0)


func strike(swing: Swing, targets: Array[ArenaSession.Target]) -> StrikeReport:
	var is_special := swing.kind == Swing.Kind.SPECIAL
	if fight.boss and fight.boss.swallowed:
		fight.boss.swallowed.strike(swing)
	var report := _settle(
		fight.strike(swing, targets, _beam_power()), Cause.SPECIAL if is_special else Cause.SWORD)
	if not report.hits.is_empty():
		_counter.spend()
	if report.is_critical:
		critical_landed.emit()
	if not report.hits.is_empty() and _is_last_breath():
		_tell_worked(ItemCatalog.LAST_BREATH)
	if PowersAtWork.is_reflected(swing):
		_tell_worked(ItemCatalog.MIRROR_SHARD)
	if not is_special:
		_fill_special(report)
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
	if _state != State.FIGHTING or second_move == null or not _second.try_spend():
		return null
	_tell(Lesson.Deed.SECOND_MOVE)
	return SecondStrike.new(second_move, origin, direction, _walls)


## Returns null when there is no spell, or it has not returned yet.
func try_cast(
	origin: Vector2, direction: Vector2, targets: Array[ArenaSession.Target]
) -> SpellCast:
	if _state != State.FIGHTING or not spells.try_spend():
		return null
	var enemy_ids := fight.cast(spells.spell, origin, direction, targets)
	return SpellCast.new(
		spells.spell, PlacedBeam.new(spells.spell.area, origin, direction), enemy_ids)


## What the fires of a spell do in this time.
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


## The path of a dash. Harmless without the light trail.
func trail_struck(enemy_ids: Array[int]) -> StrikeReport:
	if not has_light_trail:
		return StrikeReport.new()
	var report := fight.damage_enemies(enemy_ids, TRAIL_DAMAGE, StrikeReport.Source.TRAIL)
	if is_trail_burning:
		report.caught_fire = fight.ignite(enemy_ids)
	return _settle_with_charge(report)


func dash_began() -> void:
	fight.dash_began()
	_tell(Lesson.Deed.DASH)


## A blow was escaped at the very last moment.
func dodge_perfectly() -> void:
	_counter.earn()
	_charge.add_dodge()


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


func choose_reward(index: int) -> void:
	if _state == State.REWARD:
		reward.choose(index)
		_advance()


func choose_spell(index: int) -> void:
	if _state == State.LEARNING:
		spells.learn(spell_options[index])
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
	var power := LAST_BREATH_POWER if _is_last_breath() else 1.0
	return power * CounterBlow.POWER if _counter.is_ready else power


func _is_last_breath() -> bool:
	return hearts.current == 1 and inventory.has(ItemCatalog.LAST_BREATH)


func _tell_worked(item_id: StringName) -> void:
	if inventory.has(item_id):
		power_worked.emit(item_id)


func _on_item_added(item: Item) -> void:
	if item.id == ItemCatalog.GREEDY_LIGHT:
		hearts.lower_maximum()


func _settle(report: StrikeReport, cause := Cause.OTHER) -> StrikeReport:
	# There is nothing to buy in the prologue.
	if course == null:
		wallet.earn(report.gold)
	fight.settle_images(report)
	for item_id in PowersAtWork.in_report(report, cause == Cause.TRAP):
		_tell_worked(item_id)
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
	_step_index += 1
	var step := _route.steps[_step_index]
	match step.kind:
		RunRoute.Kind.SHOP:
			_open_shop(step)
		RunRoute.Kind.SPELL:
			_state = State.LEARNING
		RunRoute.Kind.BOSS:
			_enter(step, [[chapter.boss]])
			boss_met.emit()
		RunRoute.Kind.ROOM:
			_enter_room(step)


func _open_shop(step: RunRoute.Step) -> void:
	var price_factor := SHOP_PRICE_FACTORS[step.number - 1] * item_price_factor
	shop = Shop.new(
		wallet, hearts, inventory, _random, price_factor, _items, difficulty.heart_price_factor)
	_state = State.SHOPPING


func _enter_room(step: RunRoute.Step) -> void:
	_is_room_cursed = _is_next_room_cursed
	_is_blow_cursed = _is_room_cursed
	_is_next_room_cursed = false
	var factor := HARD_BUDGET_FACTOR if _is_room_hard else 1.0
	if _is_room_cursed:
		factor += CURSE_BUDGET_SHARE
	_room_budget = roundi(step.budget * factor * difficulty.budget_factor)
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
	_waves = WaveDirector.new(waves)
	_state = State.FIGHTING
	if inventory.grants_shield:
		hearts.raise_shield()
