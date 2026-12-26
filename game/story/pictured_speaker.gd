class_name PicturedSpeaker
extends Speaker
## Somebody who is only drawn in a picture that fills the screen.

## From the top left corner of the screen to its bottom right one.
var _place: Vector2


func _init(place: Vector2) -> void:
	super(null, 0.0)
	_place = place


func is_here() -> bool:
	return true


## Away from the middle, where the others are drawn.
func lean() -> float:
	return 1.0 if _place.x < 0.5 else 0.0


func mouth_on(screen: Viewport) -> Vector2:
	return screen.get_visible_rect().size * _place
