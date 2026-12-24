class_name StorySubtitle
extends Control
## The narrator's words at the bottom of the screen, and their voice.

const FADE_SECONDS := 0.5

var _tween: Tween

@onready var _text: Label = %Text
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	modulate.a = 0.0


func say(line: StoryLine) -> void:
	_text.text = line.text
	modulate.a = 0.0
	_fade_to(1.0)
	_voice.stream = line.voices.get(Preferences.settings.language)
	_voice.play()


func clear() -> void:
	_fade_to(0.0)


func _fade_to(alpha: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", alpha, FADE_SECONDS)
