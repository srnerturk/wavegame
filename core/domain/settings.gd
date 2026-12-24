class_name Settings
extends RefCounted
## What the player has chosen about sound, picture and language.

signal changed

enum Shake { OFF, LITTLE, FULL }

const LANGUAGES: Array[String] = ["tr", "en"]
const FOREIGN_LANGUAGE := "en"
const LOUDEST := 10
const SHAKE_STRENGTHS: Array[float] = [0.0, 0.4, 1.0]

var language: String:
	set(value):
		_change(&"language", value if value in LANGUAGES else FOREIGN_LANGUAGE)
	get:
		return _values[&"language"]
var music_volume: int:
	set(value):
		_change(&"music_volume", clampi(value, 0, LOUDEST))
	get:
		return _values[&"music_volume"]
var effects_volume: int:
	set(value):
		_change(&"effects_volume", clampi(value, 0, LOUDEST))
	get:
		return _values[&"effects_volume"]
var interface_volume: int:
	set(value):
		_change(&"interface_volume", clampi(value, 0, LOUDEST))
	get:
		return _values[&"interface_volume"]
var shake: Shake:
	set(value):
		_change(&"shake", clampi(value, Shake.OFF, Shake.FULL))
	get:
		return _values[&"shake"]
## For eyes that sudden light tires.
var has_soft_flashes: bool:
	set(value):
		_change(&"has_soft_flashes", value)
	get:
		return _values[&"has_soft_flashes"]
var is_fullscreen: bool:
	set(value):
		_change(&"is_fullscreen", value)
	get:
		return _values[&"is_fullscreen"]

## From 0, still, to 1.
var shake_strength: float:
	get:
		return SHAKE_STRENGTHS[shake]

var _values: Dictionary[StringName, Variant] = {
	&"language": FOREIGN_LANGUAGE,
	&"music_volume": LOUDEST,
	&"effects_volume": LOUDEST,
	&"interface_volume": LOUDEST,
	&"shake": Shake.FULL,
	&"has_soft_flashes": false,
	&"is_fullscreen": true,
}


## The language a new player is greeted in, from the computer's own, like "tr_TR".
static func language_for(locale: String) -> String:
	var spoken := locale.left(2)
	return spoken if spoken in LANGUAGES else FOREIGN_LANGUAGE


func _change(choice: StringName, value: Variant) -> void:
	if _values[choice] == value:
		return
	_values[choice] = value
	changed.emit()
