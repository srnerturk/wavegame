class_name RunRecord
extends RefCounted
## What happened in one run, for whoever balances the game.

## Left means that the player gave up or went away.
enum Outcome { WON, DIED, LEFT }


class RoomRecord:
	extends RefCounted

	var number: int
	var layout: StringName
	var is_boss: bool
	## Of fighting. The way to the door does not count.
	var seconds := 0.0
	## In the purse once the room was over.
	var gold := 0
	## By what took them.
	var hearts_lost: Dictionary[StringName, int] = {}

	func _init(p_number: int, p_layout: StringName, p_is_boss: bool) -> void:
		number = p_number
		layout = p_layout
		is_boss = p_is_boss


var chapter: StringName
var level: int
var sword: StringName
var outcome := Outcome.LEFT
## Empty unless the player died.
var slain_by := &""
var score := 0
## Critical blows that landed.
var criticals := 0
var items: Array[StringName] = []
var rooms: Array[RoomRecord] = []
