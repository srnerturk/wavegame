class_name Stride
extends RefCounted
## How the legs carry a body that looks one way and moves another.

## The waist gives in no further than this.
const MOST_TURN := deg_to_rad(60.0)

## How far the legs turn away from where the body looks. Positive is to its right.
var turn := 0.0
## The speed of the run. Negative runs backwards.
var pace := 0.0


## Takes the movement as the body sees it: x is ahead, y is to its right, full speed is 1 long.
static func towards(movement: Vector2) -> Stride:
	var stride := Stride.new()
	if movement.is_zero_approx():
		return stride
	var is_backing := movement.x < -0.001
	var course := -movement if is_backing else movement
	stride.turn = clampf(course.angle(), -MOST_TURN, MOST_TURN)
	stride.pace = -movement.length() if is_backing else movement.length()
	return stride
