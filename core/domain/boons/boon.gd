class_name Boon
extends RefCounted
## A gift of the candle maker for one run. An ordinary one gives a move an element.
## A rare one has a rule of its own, and sits on no move.

enum Move { NONE, FINISHER, DASH, THROW, SPECIAL }
enum Element { NONE, FIRE, ICE, SPARK }

## What the path of a dash does before its element takes hold.
const PATH_DAMAGE := 6
const SPARK_DAMAGE := 6
const SPARK_LEAPS := 2
const PAIRED_SPARK_LEAPS := 4
## How long two boons of ice hold somebody. A special attack of ice holds them for Frost.SECONDS.
const FROST_SECONDS := 1.0

var id: StringName:
	get:
		return _id

var move: Move:
	get:
		return _move

var element: Element:
	get:
		return _element

var is_rare: bool:
	get:
		return _move == Move.NONE

var _id: StringName
var _move: Move
var _element: Element


func _init(p_id: StringName, p_move := Move.NONE, p_element := Element.NONE) -> void:
	_id = p_id
	_move = p_move
	_element = p_element
