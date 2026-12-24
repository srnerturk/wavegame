class_name RunSession
extends RefCounted
## One run, from the first room to death or the last door.

enum State { FIGHTING, DOOR_OPEN, SHOPPING, REWARD, ENDED }

const HEARTS := 5
const SHOP_PRICE_FACTORS: Array[float] = [1.0, 1.5]
const HARD_BUDGET_FACTOR := 1.5
## Low enough that traps alone do not empty a room.
const HAZARD_DAMAGE := 5
const BOMBER_DAMAGE := 10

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

var room_budget: int:
	get:
		return _room_budget

## Whether the open door has a harder, rewarding one beside it.
var offers_hard_door: bool:
	get:
		return (
			_state == State.DOOR_OPEN
			and _step_index + 1 < _route.steps.size()
			and _route.steps[_step_index + 1].has_hard_version
		)

var total_score: int:
	get:
		return fight.total_score

var hearts := Hearts.new(HEARTS)
var wallet := Wallet.new()
var inventory := Inventory.new()
var fight: ArenaSession
## The shop being visited. Null until the first visit.
var shop: Shop
## The reward being chosen. Null until a hard room is beaten.
var reward: Reward

var _random: RandomSource
var _route: RunRoute
var _step_index := -1
var _room: RunRoute.Step
var _room_budget: int
var _is_room_hard := false
var _waves: WaveDirector
var _state := State.FIGHTING
var _did_win := false


func _init(sword: Sword, walls: WallProbe, random: RandomSource) -> void:
	_random = random
	_route = RunRoute.new(random)
	fight = ArenaSession.new(sword, inventory, walls)
	_advance()


## Returns the kinds of enemies that come out now.
func tick(delta: float) -> Array[StringName]:
	var is_fighting := _state == State.FIGHTING
	fight.tick(delta, is_fighting)
	if not is_fighting:
		return []
	return _waves.tick(delta, fight.count_alive())


func add_enemy(id: int, kind: StringName) -> void:
	fight.add_enemy(id, EnemyCatalog.find(kind))


func strike(swing: Swing, targets: Array[ArenaSession.Target]) -> StrikeReport:
	return _settle(fight.strike(swing, targets))


func hazard_struck(enemy_ids: Array[int]) -> StrikeReport:
	return _settle(fight.damage_enemies(enemy_ids, HAZARD_DAMAGE))


func bomber_struck(enemy_ids: Array[int]) -> StrikeReport:
	return _settle(fight.damage_enemies(enemy_ids, BOMBER_DAMAGE))


## An enemy that destroys itself is gone, but nobody is paid for it.
func enemy_expired(id: int) -> void:
	if fight.remove_enemy(id):
		_count_deaths(1)


func player_was_hit() -> Hearts.Outcome:
	var outcome := hearts.take_hit()
	if outcome != Hearts.Outcome.BLOCKED:
		fight.break_combo()
	if outcome == Hearts.Outcome.DIED:
		_state = State.ENDED
	return outcome


func enter_door(is_hard: bool = false) -> void:
	if _state != State.DOOR_OPEN:
		return
	if _is_room_hard:
		_is_room_hard = false
		reward = Reward.new(wallet, inventory, _random)
		_state = State.REWARD
		return
	_is_room_hard = is_hard and offers_hard_door
	_advance()


func choose_reward(index: int) -> void:
	if _state == State.REWARD:
		reward.choose(index)
		_advance()


func leave_shop() -> void:
	if _state == State.SHOPPING:
		_advance()


func _settle(report: StrikeReport) -> StrikeReport:
	wallet.earn(report.points_awarded)
	_count_deaths(report.kill_count)
	return report


func _count_deaths(count: int) -> void:
	for i in count:
		_waves.enemy_died()
	if _state == State.FIGHTING and _waves.is_cleared:
		_state = State.DOOR_OPEN


func _advance() -> void:
	_step_index += 1
	if _step_index == _route.steps.size():
		_did_win = true
		_state = State.ENDED
		return
	var step := _route.steps[_step_index]
	if step.kind == RunRoute.Kind.SHOP:
		_open_shop(step)
	else:
		_enter_room(step)


func _open_shop(step: RunRoute.Step) -> void:
	shop = Shop.new(wallet, hearts, inventory, _random, SHOP_PRICE_FACTORS[step.number - 1])
	_state = State.SHOPPING


func _enter_room(step: RunRoute.Step) -> void:
	_room = step
	_room_budget = roundi(step.budget * (HARD_BUDGET_FACTOR if _is_room_hard else 1.0))
	_waves = WaveDirector.new(
		WavePlanner.plan(_room_budget, step.wave_count, step.number, _random)
	)
	_state = State.FIGHTING
	if inventory.grants_shield:
		hearts.raise_shield()
