class_name Fade
extends CanvasLayer
## Hides the moment one room is swapped for another.

const HALF_SECONDS := 0.15

@onready var _cover: ColorRect = $Cover


## Runs the change while the screen is dark.
func through(change: Callable) -> void:
	var tween := create_tween()
	tween.tween_property(_cover, "color:a", 1.0, HALF_SECONDS)
	tween.tween_callback(change)
	tween.tween_property(_cover, "color:a", 0.0, HALF_SECONDS)
