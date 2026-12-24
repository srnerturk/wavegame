class_name Score
extends RefCounted
## Points earned during a run.

var total: int:
	get:
		return _total

var _total := 0


## Returns the points awarded.
func add(base_points: int, multiplier: int) -> int:
	var awarded := base_points * multiplier
	_total += awarded
	return awarded
