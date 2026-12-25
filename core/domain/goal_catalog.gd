class_name GoalCatalog
extends RefCounted
## Every goal the game knows. What no goal opens is there from the start.

const BOSS_MET := &"boss_met"
const SLAYER := &"slayer"
const COMBO := &"combo"
const BOSS_SLAIN := &"boss_slain"
const SPECIAL_KILLS := &"special_kills"
const ICE_KILLS := &"ice_kills"
const HIGH_SCORE := &"high_score"
const LAST_HEART := &"last_heart"
const TRAPPER := &"trapper"
const RAMPARTS_ENTERED := &"ramparts_entered"
const COMMANDER_SLAIN := &"commander_slain"
const CRITICALS := &"criticals"
const BRIGHT_RUN := &"bright_run"

const SPEAR := &"spear"
const HAMMER := &"hammer"
const DAGGERS := &"daggers"
const WHIP := &"whip"

static var _goals: Array[Goal] = [
	Goal.new(BOSS_MET, SPEAR, 1),
	Goal.new(SLAYER, HAMMER, 1000, true),
	Goal.new(COMBO, ItemCatalog.CHAIN_SPARK, Combo.MAX_MULTIPLIER),
	Goal.new(BOSS_SLAIN, ItemCatalog.ECHO, 1),
	Goal.new(SPECIAL_KILLS, ItemCatalog.BLACK_HOLE, 10),
	Goal.new(ICE_KILLS, ItemCatalog.BRITTLE_ICE, 50),
	Goal.new(HIGH_SCORE, ItemCatalog.GREEDY_LIGHT, 50000),
	Goal.new(LAST_HEART, ItemCatalog.LAST_BREATH, 1),
	Goal.new(TRAPPER, ItemCatalog.TRAP_MASTER, 30, true),
	Goal.new(RAMPARTS_ENTERED, DAGGERS, 1),
	Goal.new(COMMANDER_SLAIN, WHIP, 1),
	Goal.new(CRITICALS, ItemCatalog.BLIND_SPOT, 50, true),
	Goal.new(BRIGHT_RUN, ItemCatalog.GLARE, 15),
]


static func all() -> Array[Goal]:
	return _goals


static func find(id: StringName) -> Goal:
	for goal in _goals:
		if goal.id == id:
			return goal
	return null


## The goal that opens this sword or item. Null when it was never locked.
static func opening(content_id: StringName) -> Goal:
	for goal in _goals:
		if goal.unlocks == content_id:
			return goal
	return null
