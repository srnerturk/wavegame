class_name PicturePlan
## How the chosen picture is brought onto the window and the screen.

const LOCKED_RATE := 60
## Faster screens show the difference no more, but the computer would pay for it.
const MOST_STEPS := 144
const NO_LIMIT := 0
const SHAPE := 16.0 / 9.0


## How large the world is drawn, as a share of the window. Texts and menus always keep the sharpness of the window.
static func world_scale(picture_height: int, window_height: int) -> float:
	return minf(1.0, float(picture_height) / window_height) if window_height > 0 else 1.0


static func window_size(picture_height: int, room: Vector2i) -> Vector2i:
	var height := minf(picture_height, minf(room.y, room.x / SHAPE))
	return Vector2i(roundi(height * SHAPE), roundi(height))


## Bodies move in steps. To look smooth, there must be as many as pictures.
static func steps_per_second(is_free: bool, screen_rate: float) -> int:
	return clampi(roundi(screen_rate), LOCKED_RATE, MOST_STEPS) if is_free else LOCKED_RATE


static func most_frames(is_free: bool) -> int:
	return NO_LIMIT if is_free else LOCKED_RATE
