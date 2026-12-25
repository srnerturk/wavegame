class_name Fade
extends CanvasLayer
## Hides the moment one room is swapped for another.

const HALF_SECONDS := 0.15

@onready var _cover: ColorRect = $Cover
@onready var _note: Label = %Note


## Runs the change while the screen is dark.
func through(change: Callable) -> void:
	var tween := create_tween()
	tween.tween_property(_cover, "color:a", 1.0, HALF_SECONDS)
	tween.tween_callback(change)
	tween.tween_property(_cover, "color:a", 0.0, HALF_SECONDS)


## Stays dark, and says why, until it is opened.
func close(note_key: String) -> void:
	_cover.color.a = 1.0
	_note.text = note_key
	_note.show()


func open() -> void:
	_note.hide()
	create_tween().tween_property(_cover, "color:a", 0.0, HALF_SECONDS)
