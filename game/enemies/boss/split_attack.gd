class_name SplitAttack
extends BossAttack
## He splits before the eyes of his prey, once nothing is left of the last images.

const CAST := &"cast"
const LANDS_AT := 0.7
const SECONDS := 1.3
const COUNT := 3

var _has_split := false


func _is_in_place() -> bool:
	return get_tree().get_nodes_in_group(Enemy.IMAGES).is_empty()


func _begin() -> void:
	_has_split = false
	_boss.perform(CAST)


func _proceed(_delta: float) -> bool:
	if _seconds >= LANDS_AT and not _has_split:
		_has_split = true
		var places := SplitPlaces.find(_boss, COUNT)
		if places.is_empty():
			return true
		places.shuffle()
		var sage := _boss as ShadowSage
		sage.rise_at(places.pop_back())
		sage.split.emit(places)
	return _seconds >= SECONDS
