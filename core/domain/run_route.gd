class_name RunRoute
extends RefCounted
## The rooms and shops of one run, from its entrance to the boss.

enum Kind { ROOM, SHOP, BOSS, SPELL }

const BUDGETS: Array[int] = [24, 28, 32, 36, 42, 48, 52, 58]
const ROOMS_WITH_TWO_WAVES := 2
## A shop follows these rooms.
const ROOMS_BEFORE_SHOPS: Array[int] = [3, 7]
## A spell is learned after this room.
const ROOM_BEFORE_SPELL := 2
## A cursed chest shows itself once these are cleared.
const ROOMS_WITH_CHEST: Array[int] = [4, 6]
const BOSS_LAYOUT := &"open_hall"
const ROOMS_WITH_HARD_VERSION: Array[int] = [5, 8]


class Step:
	extends RefCounted

	var kind: Kind
	## Counts rooms and shops separately, starting from 1.
	var number: int
	var budget: int
	var wave_count: int
	var layout: StringName
	var has_hard_version := false


var steps: Array[Step]:
	get:
		return _steps

var _steps: Array[Step] = []


func _init(random: RandomSource) -> void:
	var previous_layout := &""
	for index in BUDGETS.size():
		var room_number := index + 1
		var layouts := LayoutCatalog.suited_for(room_number)
		layouts.erase(previous_layout)
		previous_layout = layouts[random.pick_index(layouts.size())]
		_steps.append(_room(room_number, previous_layout))
		if room_number in ROOMS_BEFORE_SHOPS:
			_steps.append(_shop(ROOMS_BEFORE_SHOPS.find(room_number) + 1))
		if room_number == ROOM_BEFORE_SPELL:
			_steps.append(_spell())
	_steps.append(_boss())


func _room(number: int, layout: StringName) -> Step:
	var step := Step.new()
	step.kind = Kind.ROOM
	step.number = number
	step.budget = BUDGETS[number - 1]
	step.wave_count = 2 if number <= ROOMS_WITH_TWO_WAVES else 3
	step.layout = layout
	step.has_hard_version = number in ROOMS_WITH_HARD_VERSION
	return step


func _shop(number: int) -> Step:
	var step := Step.new()
	step.kind = Kind.SHOP
	step.number = number
	return step


func _spell() -> Step:
	var step := Step.new()
	step.kind = Kind.SPELL
	return step


func _boss() -> Step:
	var step := Step.new()
	step.kind = Kind.BOSS
	step.layout = BOSS_LAYOUT
	return step
