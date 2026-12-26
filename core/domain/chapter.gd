class_name Chapter
extends RefCounted
## What makes one chapter differ from another: where it plays, who comes, and how hard it is.

const SHORT_WAVES := 2
const USUAL_WAVES := 3

var id: StringName
## What the enemies of each room cost together, on the first level.
var budgets: Array[int]
var layouts: Array[StringName]
var boss: StringName
var boss_layout: StringName
## Taught in the first room instead of its waves. Empty in every chapter but the prologue.
var lessons: Array[Lesson] = []
## The goal that opens this chapter. Empty when it is there from the start.
var opened_by := &""
## Or the chapter whose first level has to be beaten before.
var opened_after := &""
## The goals reached by setting foot in it, by meeting its boss and by slaying it, if there are any.
var entry_goal := &""
var meeting_goal := &""
var victory_goal := &""
## Reached by slaying its boss without a wound, and by leaving its rooms without one.
var flawless_goal := &""
var untouched_goal := &""
## Most of every wave.
var crowd := EnemyCatalog.RUNNER
## Comes out side by side now and then, and always in the last wave.
var pack := EnemyCatalog.SWARMLING
var elites: Array[StringName] = [
	EnemyCatalog.ELITE_RUNNER, EnemyCatalog.ELITE_ARCHER, EnemyCatalog.ELITE_SHIELDBEARER
]
## Waits in every room behind a hard door. Empty when nobody does.
var lurker := &""
## Rooms that do not come before this number.
var late_layouts: Dictionary[StringName, int] = {}
## The first rooms are over sooner.
var short_rooms := 0
## Specials may take up to this share of a budget, so the crowd never disappears.
var special_share := 0.5
var first_room_with_elites := 6
## How much its budgets grow with each step of a level.
var growth := 0.28
## Its enemies endure this many times as much. Those who fall at one blow still do.
var endurance := 1.0
## Follows what a run earns here, because more enemies also pay more.
var price_factor := 1.0

## The room that introduces each special enemy.
var _enemies: Dictionary[StringName, int]
## The room that introduces each hazard.
var _hazards: Dictionary[LayoutCatalog.HazardKind, int]


func _init(
	p_id: StringName, p_budgets: Array[int], p_layouts: Array[StringName],
	enemies: Dictionary[StringName, int], hazards: Dictionary[LayoutCatalog.HazardKind, int]
) -> void:
	id = p_id
	budgets = p_budgets
	layouts = p_layouts
	_enemies = enemies
	_hazards = hazards


func ending_with(p_boss: StringName, p_boss_layout: StringName) -> Chapter:
	boss = p_boss
	boss_layout = p_boss_layout
	return self


func waves_in(room_number: int) -> int:
	return SHORT_WAVES if room_number <= short_rooms else USUAL_WAVES


func first_room_of(enemy: StringName) -> int:
	return _enemies[enemy]


## Whoever has no room of its own is known from the start.
func is_known_in(room_number: int, enemy: StringName) -> bool:
	return _enemies.get(enemy, 1) <= room_number


func specials_known_in(room_number: int) -> Array[EnemyKind]:
	var kinds: Array[EnemyKind] = []
	for enemy in _enemies:
		if _enemies[enemy] <= room_number:
			kinds.append(EnemyCatalog.find(enemy))
	return kinds


## A room that introduces a hazard always contains it.
func layouts_suited_for(room_number: int) -> Array[StringName]:
	var introduced: Variant = _hazards.find_key(room_number)
	return layouts.filter(func(layout: StringName) -> bool:
		if late_layouts.get(layout, 1) > room_number:
			return false
		var hazard := LayoutCatalog.HAZARDS[layout]
		return hazard == introduced if introduced != null else _hazards[hazard] <= room_number)
