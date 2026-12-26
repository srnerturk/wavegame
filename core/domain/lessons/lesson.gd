class_name Lesson
extends RefCounted
## One thing that a new player learns by doing it.

enum Deed {
	MEET,  ## Hears the candle maker to the end.
	DASH,
	FINISHER,  ## The last blow of a series, whether it strikes somebody or not.
	SLAY,
	SECOND_MOVE,
	SPECIAL,
}

var id: StringName
var deed: Deed
## How often it has to be done.
var times: int
## Come out when the lesson begins, and all have to fall.
var foes: Array[StringName] = []
## The part of the room it takes place in, starting from 1.
var section: int
## Whether the way to the next part is free afterwards.
var opens_gate := false
var text_key: String:
	get:
		return "LESSON_%s" % String(id).to_upper()


func _init(p_id: StringName, p_deed: Deed, p_times: int, p_section: int) -> void:
	id = p_id
	deed = p_deed
	times = p_times
	section = p_section


func against(p_foes: Array[StringName]) -> Lesson:
	foes = p_foes
	return self


func opening_gate() -> Lesson:
	opens_gate = true
	return self
