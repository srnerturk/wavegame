class_name Item
extends RefCounted
## Something bought during a run. Each kind of power is optional.

var id: StringName
var price: int
var shape: ShapeEffect
var blast: DeathBlast
var chill: Chill
var grants_shield := false
## Another item without which this one does nothing. Empty when it works alone.
var needs := &""


func _init(p_id: StringName, p_price: int) -> void:
	id = p_id
	price = p_price


func with_shape(effect: ShapeEffect) -> Item:
	shape = effect
	return self


func with_blast(effect: DeathBlast) -> Item:
	blast = effect
	return self


func with_chill(effect: Chill) -> Item:
	chill = effect
	return self


func with_shield() -> Item:
	grants_shield = true
	return self


func that_needs(item_id: StringName) -> Item:
	needs = item_id
	return self
