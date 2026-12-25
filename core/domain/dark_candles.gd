class_name DarkCandles
extends RefCounted
## The candles that stand in a room, dark at first. A blow of light lights whatever it touches, in any order.

## Generous, for whoever aims at a candle in the dark.
const RADIUS := 0.45
## How far the light of a burning one tells the truth.
const LIGHT_RADIUS := 4.0

var _places: Array[Vector2]
var _lit: Array[int] = []


func _init(places: Array[Vector2]) -> void:
	_places = places


## Returns the candles that catch fire now.
func light(swing: Swing) -> Array[int]:
	var caught := touched_by(swing).filter(func(i: int) -> bool: return not is_lit(i))
	_lit.append_array(caught)
	return caught


## Burning ones too.
func touched_by(swing: Swing) -> Array[int]:
	var touched: Array[int] = []
	for i in _places.size():
		if not swing.beams_covering(_places[i], RADIUS).is_empty():
			touched.append(i)
	return touched


func light_all() -> void:
	_lit.assign(range(_places.size()))


func go_out(index: int) -> void:
	_lit.erase(index)


## The flame that has burned longest.
func lose_one() -> void:
	_lit.pop_front()


func go_all_out() -> void:
	_lit.clear()


func is_lit(index: int) -> bool:
	return index in _lit


func count() -> int:
	return _places.size()


func count_dark() -> int:
	return _places.size() - _lit.size()


func shine_on(place: Vector2) -> bool:
	return _lit.any(func(i: int) -> bool: return _places[i].distance_to(place) <= LIGHT_RADIUS)
