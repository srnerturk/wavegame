class_name ChapterCatalog
extends RefCounted
## Every chapter, in the order of the story. The prologue stands apart: it is neither won nor on a level.

const CRYPT := &"crypt"
const FADING_CATHEDRAL := &"fading_cathedral"
const FROZEN_RAMPARTS := &"frozen_ramparts"
const SUNKEN_LIBRARY := &"sunken_library"
const BROKEN_PALACE := &"broken_palace"

static var _chapters: Array[Chapter] = [
	_fading_cathedral(), _frozen_ramparts(), _sunken_library(), _broken_palace()]
static var _prologue := _crypt()


static func all() -> Array[Chapter]:
	return _chapters


static func first() -> Chapter:
	return _chapters[0]


## Its end is the end of the whole story.
static func is_last(chapter: Chapter) -> bool:
	return chapter == _chapters.back()


## Where the knight wakes up and the player learns to play.
static func prologue() -> Chapter:
	return _prologue


static func find(id: StringName) -> Chapter:
	if id == CRYPT:
		return _prologue
	return _chapters[_chapters.find_custom(func(chapter: Chapter) -> bool: return chapter.id == id)]


## The budget is what all its enemies cost together.
static func _crypt() -> Chapter:
	var chapter := Chapter.new(CRYPT, [17], [&"crypt"], {}, {LayoutCatalog.HazardKind.SPIKES: 1})
	var last_foes: Array[StringName] = []
	last_foes.resize(16)
	last_foes.fill(EnemyCatalog.SWARMLING)
	for i in 4:
		last_foes[i * 4] = EnemyCatalog.RUNNER
	chapter.lessons = [
		Lesson.new(&"walk", Lesson.Deed.MEET, 1, 1),
		Lesson.new(&"dash", Lesson.Deed.DASH, 2, 1).opening_gate(),
		Lesson.new(&"strike", Lesson.Deed.FINISHER, 1, 2),
		Lesson.new(&"dodge", Lesson.Deed.SLAY, 3, 2).against(
			[EnemyCatalog.RUNNER, EnemyCatalog.RUNNER, EnemyCatalog.RUNNER]).opening_gate(),
		Lesson.new(&"throw", Lesson.Deed.SECOND_MOVE, 1, 3).against(
			[EnemyCatalog.ARCHER, EnemyCatalog.ARCHER]),
		Lesson.new(&"special", Lesson.Deed.SPECIAL, 1, 3).against(last_foes),
	]
	return chapter.ending_with(EnemyCatalog.GRAVEDIGGER, &"crypt_hall")


static func _fading_cathedral() -> Chapter:
	var chapter := Chapter.new(
		FADING_CATHEDRAL,
		[23, 27, 30, 34, 40, 46, 49, 55],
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
	chapter.growth = 0.4
	chapter.meeting_goal = GoalCatalog.BOSS_MET
	chapter.victory_goal = GoalCatalog.BOSS_SLAIN
	chapter.flawless_goal = GoalCatalog.GOLEM_FLAWLESS
	chapter.untouched_goal = GoalCatalog.UNTOUCHED_ROOMS
	return chapter.ending_with(EnemyCatalog.EMBER_GOLEM, &"open_hall")


static func _frozen_ramparts() -> Chapter:
	var chapter := Chapter.new(
		FROZEN_RAMPARTS,
		[35, 41, 53, 59, 70, 80, 87, 97],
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
	chapter.special_share = 0.57
	chapter.first_room_with_elites = 3
	chapter.price_factor = 1.2
	chapter.opened_by = GoalCatalog.BOSS_SLAIN
	chapter.entry_goal = GoalCatalog.RAMPARTS_ENTERED
	chapter.victory_goal = GoalCatalog.COMMANDER_SLAIN
	chapter.flawless_goal = GoalCatalog.COMMANDER_FLAWLESS
	return chapter.ending_with(EnemyCatalog.DAWNLESS_COMMANDER, &"commander_yard")


static func _sunken_library() -> Chapter:
	var chapter := Chapter.new(
		SUNKEN_LIBRARY,
		[52, 60, 77, 88, 104, 117, 129, 142],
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
	chapter.price_factor = 2.5
	chapter.growth = 0.26
	chapter.opened_by = GoalCatalog.COMMANDER_SLAIN
	chapter.flawless_goal = GoalCatalog.SAGE_FLAWLESS
	return chapter.ending_with(EnemyCatalog.SHADOW_SAGE, &"sage_hall")


static func _broken_palace() -> Chapter:
	var chapter := Chapter.new(
		BROKEN_PALACE,
		[72, 83, 106, 123, 142, 161, 178, 195],
		[
			&"marble_court", &"long_gallery", &"windy_passage", &"pennant_court", &"broken_bridge",
			&"pendulum_yard", &"ring_terrace", &"throne_stairs",
		],
		{
			EnemyCatalog.SHIELDBEARER: 1, EnemyCatalog.RAM_BEARER: 3, EnemyCatalog.CHAIN_WARDEN: 5,
		},
		{
			LayoutCatalog.HazardKind.NONE: 1, LayoutCatalog.HazardKind.WIND: 3,
			LayoutCatalog.HazardKind.BALLS: 5,
		})
	chapter.late_layouts = {&"broken_bridge": 4, &"ring_terrace": 7, &"throne_stairs": 7}
	chapter.crowd = EnemyCatalog.HOLLOW_ARMOUR
	chapter.pack = EnemyCatalog.STONE_WHELP
	chapter.elites = [
		EnemyCatalog.ELITE_HOLLOW_ARMOUR, EnemyCatalog.ELITE_RAM_BEARER,
		EnemyCatalog.ELITE_CHAIN_WARDEN,
	]
	chapter.special_share = 0.66
	chapter.first_room_with_elites = 4
	chapter.price_factor = 3.3
	chapter.endurance = 1.15
	chapter.growth = 0.215
	chapter.opened_after = SUNKEN_LIBRARY
	chapter.flawless_goal = GoalCatalog.KING_FLAWLESS
	return chapter.ending_with(EnemyCatalog.CROWNED_KING, &"throne_terrace")
