class_name Story
extends RefCounted
## The scenes that tell the story. Each is told in full only the first time.

const OPENING := &"opening"
const GOLEM_RISES := &"golem_rises"
const GOLEM_FALLS := &"golem_falls"
const RAMPARTS_OPENING := &"ramparts_opening"
const COMMANDER_RISES := &"commander_rises"
const COMMANDER_FALLS := &"commander_falls"
const SCENES: Array[StringName] = [
	OPENING, GOLEM_RISES, GOLEM_FALLS, RAMPARTS_OPENING, COMMANDER_RISES, COMMANDER_FALLS
]
