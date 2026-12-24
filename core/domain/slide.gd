class_name Slide
extends RefCounted
## How movement changes on ice.

## Metres per second gained or lost in one second.
const GRIP := 9.0


static func towards(current: Vector2, wanted: Vector2, delta: float) -> Vector2:
	return current.move_toward(wanted, GRIP * delta)
