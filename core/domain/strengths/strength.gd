class_name Strength
extends RefCounted
## A lasting candle. Each of its steps costs more wax than the one before.

var id: StringName
## One for each step.
var prices: Array[int]


func _init(p_id: StringName, p_prices: Array[int]) -> void:
	id = p_id
	prices = p_prices
