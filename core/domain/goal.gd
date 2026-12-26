class_name Goal
extends RefCounted
## Something to achieve once. It opens something for good.

var id: StringName
## The sword, item, light boon or look it opens.
var unlocks: StringName
var target: int
## Adds up over all runs, instead of having to be done at once.
var is_lifetime: bool
## The only one in which it can be reached. Empty when any will do.
var chapter := &""


func _init(p_id: StringName, p_unlocks: StringName, p_target: int, p_is_lifetime := false) -> void:
	id = p_id
	unlocks = p_unlocks
	target = p_target
	is_lifetime = p_is_lifetime


func only_in(p_chapter: StringName) -> Goal:
	chapter = p_chapter
	return self
