class_name RunRoute
extends RefCounted
## The rooms and shops of one run, from its entrance to the boss.

enum Kind { ROOM, SHOP, BOSS, SPELL }

## A shop follows these rooms.
const ROOMS_BEFORE_SHOPS: Array[int] = [3, 7]
## A spell is learned after this room.
const ROOM_BEFORE_SPELL := 2
## A cursed chest shows itself once these are cleared.
const ROOMS_WITH_CHEST: Array[int] = [4, 6]
## The candle maker has a boon to give once these are cleared.
const ROOMS_WITH_BOON: Array[int] = [1, 4, 6]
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

var _chapter: Chapter
var _steps: Array[Step] = []


func _init(random: RandomSource, chapter: Chapter = ChapterCatalog.first()) -> void:
	_chapter = chapter
	var previous_layout := &""
	var seen: Array[StringName] = []
	for index in chapter.budgets.size():
		var room_number := index + 1
		var layouts := chapter.layouts_suited_for(room_number)
		var unseen := layouts.filter(func(layout: StringName) -> bool: return not layout in seen)
		if not unseen.is_empty():
			layouts.assign(unseen)
		elif layouts.size() > 1:
			layouts.erase(previous_layout)
		previous_layout = layouts[random.pick_index(layouts.size())]
		seen.append(previous_layout)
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
	step.budget = _chapter.budgets[number - 1]
	step.wave_count = _chapter.waves_in(number)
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
	step.layout = _chapter.boss_layout
	return step
