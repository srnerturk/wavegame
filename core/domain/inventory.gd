class_name Inventory
extends RefCounted
## The items owned in this run and their combined powers.

signal item_added(item: Item)

var items: Array[Item]:
	get:
		return _items

## Null when no owned item causes explosions.
var blast: DeathBlast:
	get:
		return _blast

## Null when no owned item slows enemies.
var chill: Chill:
	get:
		return _chill

var grants_shield: bool:
	get:
		return _items.any(func(item: Item) -> bool: return item.grants_shield)

var _items: Array[Item] = []
var _shapes: Array[ShapeEffect] = []
var _blast: DeathBlast
var _chill: Chill


func add(item: Item) -> void:
	_items.append(item)
	if item.blast:
		_blast = item.blast
	if item.chill:
		_chill = item.chill
	if item.shape:
		_shapes.append(item.shape)
		_shapes.sort_custom(func(a: ShapeEffect, b: ShapeEffect) -> bool:
			return a.order() < b.order())
	item_added.emit(item)


func can_use(item: Item) -> bool:
	return item.needs.is_empty() or has(item.needs)


func has(id: StringName) -> bool:
	return _items.any(func(item: Item) -> bool: return item.id == id)


func shape(swing: Swing, walls: WallProbe) -> Swing:
	var shaped := swing
	for effect in _shapes:
		shaped = effect.apply(shaped, walls)
	return shaped
