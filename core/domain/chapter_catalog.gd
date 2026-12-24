class_name ChapterCatalog
extends RefCounted
## Every chapter, in the order of the story.

const FADING_CATHEDRAL := &"fading_cathedral"
const FROZEN_RAMPARTS := &"frozen_ramparts"

static var _chapters: Array[Chapter] = [_fading_cathedral(), _frozen_ramparts()]


static func first() -> Chapter:
	return _chapters[0]


static func find(id: StringName) -> Chapter:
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
	return chapter.ending_with(EnemyCatalog.EMBER_GOLEM, &"open_hall")


## Its own rooms, boss and some of its enemies are still to come; until then it borrows from the cathedral.
static func _frozen_ramparts() -> Chapter:
	var chapter := Chapter.new(
		FROZEN_RAMPARTS,
		[42, 49, 56, 63, 74, 84, 91, 102],
		[&"rampart_terrace"],
		{
			EnemyCatalog.FROSTLING: 1, EnemyCatalog.ARCHER: 2, EnemyCatalog.SHIELDBEARER: 3,
			EnemyCatalog.BOMBER: 4,
		},
		{LayoutCatalog.HazardKind.NONE: 1})
	chapter.crowd = EnemyCatalog.FROZEN_SOLDIER
	chapter.pack = EnemyCatalog.SNOW_WOLF
	chapter.elites = [
		EnemyCatalog.ELITE_SOLDIER, EnemyCatalog.ELITE_ARCHER, EnemyCatalog.ELITE_SHIELDBEARER
	]
	chapter.special_share = 0.62
	chapter.first_room_with_elites = 3
	chapter.price_factor = 1.35
	return chapter.ending_with(EnemyCatalog.EMBER_GOLEM, &"open_hall")
