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
	&"rampart_terrace": HazardKind.NONE,
}
