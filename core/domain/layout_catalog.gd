class_name LayoutCatalog
extends RefCounted
## The hand-made rooms and the hazard each one is known for.

enum HazardKind { NONE, SPIKES, FLAMES, FIRE_BARS, ICE, ICICLES, SHELVES }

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
	&"rampart_terrace": HazardKind.NONE,
	&"grand_stairs": HazardKind.NONE,
	&"spiked_yard": HazardKind.SPIKES,
	&"frozen_yard": HazardKind.ICE,
	&"frozen_stairs": HazardKind.ICE,
	&"icicle_walk": HazardKind.ICICLES,
	&"guarded_dais": HazardKind.ICICLES,
	&"last_watch": HazardKind.ICICLES,
	&"commander_yard": HazardKind.NONE,
	&"reading_hall": HazardKind.NONE,
	&"drowned_aisles": HazardKind.NONE,
	&"spiked_stacks": HazardKind.SPIKES,
	&"spiked_reading_room": HazardKind.SPIKES,
	&"falling_shelves": HazardKind.SHELVES,
	&"leaning_stacks": HazardKind.SHELVES,
	&"dark_archive": HazardKind.SHELVES,
	&"black_water": HazardKind.SPIKES,
	&"sage_hall": HazardKind.NONE,
	&"marble_court": HazardKind.NONE,
}
