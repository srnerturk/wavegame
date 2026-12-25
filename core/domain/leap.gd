class_name Leap
extends RefCounted
## A jump that carries its bearer over whatever is in between. Nobody can be hurt in the air.

const SECONDS := 0.42
const HEIGHT := 1.5
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var is_active: bool:
	get:
		return _seconds < SECONDS - TIME_TOLERANCE

## How high above the ground it is now.
var height: float:
	get:
		return HEIGHT * sin(PI * _seconds / SECONDS) if is_active else 0.0

var _velocity := Vector2.ZERO
var _seconds := INF


func start(direction: Vector2, distance: float) -> void:
	_velocity = direction * distance / SECONDS
	_seconds = 0.0


## Its velocity during this time.
func advance(delta: float) -> Vector2:
	if not is_active:
		return Vector2.ZERO
	var share := minf(1.0, (SECONDS - _seconds) / delta)
	_seconds += delta
	return _velocity * share
