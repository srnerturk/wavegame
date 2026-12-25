class_name Story
extends RefCounted
## The scenes that are told in full only the first time. The opening is not one of them: every run begins with it.

const GOLEM_RISES := &"golem_rises"
const GOLEM_FALLS := &"golem_falls"
const COMMANDER_RISES := &"commander_rises"
const COMMANDER_FALLS := &"commander_falls"
const SCENES: Array[StringName] = [
	GOLEM_RISES, GOLEM_FALLS, COMMANDER_RISES, COMMANDER_FALLS
]
