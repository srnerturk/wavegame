class_name PowerRow
extends HFlowContainer
## The items of this run, in the order they came.

var _seals: Dictionary[StringName, PowerSeal] = {}


func show_items(items: Array[Item]) -> void:
	for item in items:
		if not _seals.has(item.id):
			_seals[item.id] = PowerSeal.create(item)
			add_child(_seals[item.id])


## It may work before it is shown for the first time.
func show_at_work(item_id: StringName) -> void:
	if _seals.has(item_id):
		_seals[item_id].flare()
