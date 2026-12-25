class_name ChapterCatalog
extends RefCounted
## Every chapter, in the order of the story.

const FADING_CATHEDRAL := &"fading_cathedral"
const FROZEN_RAMPARTS := &"frozen_ramparts"
const SUNKEN_LIBRARY := &"sunken_library"
const BROKEN_PALACE := &"broken_palace"

static var _chapters: Array[Chapter] = [_fading_cathedral(), _frozen_ramparts(), _sunken_library()]


## Only a trial so far: it can be played, but the game does not lead there yet.
static var _trial := _broken_palace()


static func all() -> Array[Chapter]:
	return _chapters


static func first() -> Chapter:
	return _chapters[0]


static func find(id: StringName) -> Chapter:
	if id == _trial.id:
		return _trial
	return _chapters[_chapters.find_custom(func(chapter: Chapter) -> bool: return chapter.id == id)]


static func _fading_cathedral() -> Chapter:
	var chapter := Chapter.new(
		FADING_CATHEDRAL,
		[24, 28, 32, 36, 42, 48, 52, 58],
		[
			&"open_hall", &"pillars", &"split_hall", &"spike_cross", &"spike_lanes",
			&"flame_gates", &"flame_pillars", &"flame_corridor", &"fire_wheel", &"twin_wheels",
		],
		{
			EnemyCatalog.ARCHER: 3, EnemyCatalog.BOMBER: 5, EnemyCatalog.SHIELDBEARER: 6,
			EnemyCatalog.EMBER_MAGE: 8, EnemyCatalog.FROSTLING: 4, EnemyCatalog.EMBERLING: 7,
		},
		{
			LayoutCatalog.HazardKind.NONE: 1, LayoutCatalog.HazardKind.SPIKES: 2,
			LayoutCatalog.HazardKind.FLAMES: 4, LayoutCatalog.HazardKind.FIRE_BARS: 7,
		})
	chapter.short_rooms = 2
	chapter.meeting_goal = GoalCatalog.BOSS_MET
	chapter.victory_goal = GoalCatalog.BOSS_SLAIN
	return chapter.ending_with(EnemyCatalog.EMBER_GOLEM, &"open_hall")


static func _frozen_ramparts() -> Chapter:
	var chapter := Chapter.new(
		FROZEN_RAMPARTS,
		[40, 46, 60, 68, 80, 91, 99, 110],
		[
			&"rampart_terrace", &"grand_stairs", &"spiked_yard", &"frozen_yard", &"frozen_stairs",
			&"icicle_walk", &"guarded_dais", &"last_watch",
		],
		{
			EnemyCatalog.FROSTLING: 1, EnemyCatalog.RAMPART_ARCHER: 2, EnemyCatalog.SHIELDBEARER: 3,
			EnemyCatalog.BELL_RINGER: 4, EnemyCatalog.BOMBER: 5,
		},
		{
			LayoutCatalog.HazardKind.NONE: 1, LayoutCatalog.HazardKind.SPIKES: 2,
			LayoutCatalog.HazardKind.ICE: 3, LayoutCatalog.HazardKind.ICICLES: 5,
		})
	chapter.crowd = EnemyCatalog.FROZEN_SOLDIER
	chapter.pack = EnemyCatalog.SNOW_WOLF
	chapter.elites = [
		EnemyCatalog.ELITE_SOLDIER, EnemyCatalog.ELITE_RAMPART_ARCHER,
		EnemyCatalog.ELITE_SHIELDBEARER,
	]
	chapter.special_share = 0.62
	chapter.first_room_with_elites = 3
	chapter.price_factor = 1.5
	chapter.opened_by = GoalCatalog.BOSS_SLAIN
	chapter.entry_goal = GoalCatalog.RAMPARTS_ENTERED
	chapter.victory_goal = GoalCatalog.COMMANDER_SLAIN
	return chapter.ending_with(EnemyCatalog.DAWNLESS_COMMANDER, &"commander_yard")


static func _sunken_library() -> Chapter:
	var chapter := Chapter.new(
		SUNKEN_LIBRARY,
		[54, 62, 80, 92, 108, 122, 134, 148],
		[
			&"reading_hall", &"drowned_aisles", &"spiked_stacks", &"spiked_reading_room",
			&"falling_shelves", &"leaning_stacks", &"black_water", &"dark_archive",
		],
		{EnemyCatalog.MIRAGE: 1, EnemyCatalog.SCRIBE: 4, EnemyCatalog.BLIND_LIBRARIAN: 6},
		{
			LayoutCatalog.HazardKind.NONE: 1, LayoutCatalog.HazardKind.SPIKES: 3,
			LayoutCatalog.HazardKind.SHELVES: 5,
		})
	chapter.crowd = EnemyCatalog.PAGE_CREATURE
	chapter.pack = EnemyCatalog.LOOSE_PAGE
	chapter.lurker = EnemyCatalog.MIMIC
	chapter.late_layouts = {&"black_water": 7, &"dark_archive": 7}
	chapter.elites = [
		EnemyCatalog.ELITE_MIRAGE, EnemyCatalog.ELITE_SCRIBE, EnemyCatalog.ELITE_LIBRARIAN,
	]
	chapter.special_share = 0.66
	chapter.first_room_with_elites = 4
	chapter.price_factor = 2.0
	chapter.opened_by = GoalCatalog.COMMANDER_SLAIN
	return chapter.ending_with(EnemyCatalog.SHADOW_SAGE, &"sage_hall")


static func _broken_palace() -> Chapter:
	var chapter := Chapter.new(
		BROKEN_PALACE,
		[62, 72, 92, 106, 124, 140, 154, 170],
		[&"marble_court"],
		{EnemyCatalog.SHIELDBEARER: 1},
		{LayoutCatalog.HazardKind.NONE: 1})
	chapter.crowd = EnemyCatalog.HOLLOW_ARMOUR
	chapter.pack = EnemyCatalog.HOLLOW_ARMOUR
	chapter.elites = [EnemyCatalog.ELITE_SHIELDBEARER]
	chapter.first_room_with_elites = 4
	chapter.price_factor = 2.3
	return chapter.ending_with(EnemyCatalog.EMBER_GOLEM, &"open_hall")
