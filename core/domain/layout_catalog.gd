class_name LayoutCatalog
extends RefCounted
## The hand-made rooms and the hazard each one contains.

enum HazardKind { NONE, SPIKES, FLAMES, FIRE_BARS }

const HAZARDS: Dictionary[StringName, HazardKind] = {
	&"open_hall": HazardKind.NONE,
	&"pillars": HazardKind.NONE,
	&"split_hall": HazardKind.SPIKES,
	&"spike_cross": HazardKind.SPIKES,
	&"spike_lanes": HazardKind.SPIKES,
	&"flame_gates": HazardKind.FLAMES,
	&"flame_pillars": HazardKind.FLAMES,
	&"flame_corridor": HazardKind.FLAMES,
	&"fire_wheel": HazardKind.FIRE_BARS,
	&"twin_wheels": HazardKind.FIRE_BARS,
}
const FIRST_ROOMS: Dictionary[HazardKind, int] = {
	HazardKind.NONE: 1, HazardKind.SPIKES: 2, HazardKind.FLAMES: 4, HazardKind.FIRE_BARS: 7
}


## A room that introduces a hazard always contains it.
static func suited_for(room_number: int) -> Array[StringName]:
	var introduced: Variant = FIRST_ROOMS.find_key(room_number)
	return HAZARDS.keys().filter(func(id: StringName) -> bool:
		if introduced != null:
			return HAZARDS[id] == introduced
		return FIRST_ROOMS[HAZARDS[id]] <= room_number)
