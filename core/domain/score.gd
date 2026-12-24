class_name Score
extends RefCounted
## Points earned during a run.

var total: int:
	get:
		return _total

var _total := 0


## Returns the points awarded.
func add(base_points: int, multiplier: int, bonus: float = 1.0) -> int:
	var awarded := roundi(base_points * multiplier * bonus)
	_total += awarded
	return awarded
