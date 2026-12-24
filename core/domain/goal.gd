class_name Goal
extends RefCounted
## Something to achieve once. It opens a sword or an item for good.

var id: StringName
## The sword or item it opens.
var unlocks: StringName
var target: int
## Adds up over all runs, instead of having to be done at once.
var is_lifetime: bool


func _init(p_id: StringName, p_unlocks: StringName, p_target: int, p_is_lifetime := false) -> void:
	id = p_id
	unlocks = p_unlocks
	target = p_target
	is_lifetime = p_is_lifetime
