class_name StorySubtitle
extends Control
## The words of the story at the bottom of the screen.

const FADE_SECONDS := 0.5

var _tween: Tween

@onready var _text: Label = %Text


func _ready() -> void:
	modulate.a = 0.0


func say(text: String) -> void:
	_text.text = text
	modulate.a = 0.0
	_fade_to(1.0)


func clear() -> void:
	_fade_to(0.0)


func _fade_to(alpha: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", alpha, FADE_SECONDS)
