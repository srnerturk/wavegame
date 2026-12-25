class_name ShrinkingShelf
extends Container
## Shows what stands on it at full size, or as much smaller as it takes to fit beside each other on the screen.

const MOST_WIDTH := 1820.0


func _get_minimum_size() -> Vector2:
	var goods := _goods()
	return goods.get_combined_minimum_size() * _share(goods) if goods else Vector2.ZERO


func _notification(what: int) -> void:
	if what != NOTIFICATION_SORT_CHILDREN:
		return
	var goods := _goods()
	goods.position = Vector2.ZERO
	goods.size = goods.get_combined_minimum_size()
	goods.scale = Vector2.ONE * _share(goods)


func _share(goods: Control) -> float:
	return minf(1.0, MOST_WIDTH / maxf(1.0, goods.get_combined_minimum_size().x))


func _goods() -> Control:
	return get_child(0) if get_child_count() > 0 else null
