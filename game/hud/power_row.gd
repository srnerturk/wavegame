class_name PowerRow
extends HFlowContainer
## The items and the boons of this run, in the order they came.

var _seals: Dictionary[StringName, PowerSeal] = {}


func show_items(items: Array[Item]) -> void:
	for item in items:
		if not _seals.has(item.id):
			_add(item.id, PowerSeal.of_item(item))


func show_boons(boons: Array[Boon]) -> void:
	for boon in boons:
		if not _seals.has(boon.id):
			_add(boon.id, PowerSeal.of_boon(boon))


## It may work before it is shown for the first time.
func show_at_work(id: StringName) -> void:
	if _seals.has(id):
		_seals[id].flare()


func _add(id: StringName, seal: PowerSeal) -> void:
	_seals[id] = seal
	add_child(seal)
