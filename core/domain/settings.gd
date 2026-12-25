class_name Settings
extends RefCounted
## What the player has chosen about sound, picture and language.

signal changed

enum Shake { OFF, LITTLE, FULL }

const LANGUAGES: Array[String] = ["tr", "en"]
const FOREIGN_LANGUAGE := "en"
const LOUDEST := 10
## How many lines the world is drawn with.
const PICTURE_HEIGHTS: Array[int] = [720, 1080, 1440, 2160]
## Sharp on almost any screen, at less than half the work of the finest.
const USUAL_PICTURE_HEIGHT := 1440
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
var picture_height: int:
	set(value):
		_change(&"picture_height", _nearest_picture_height(value))
	get:
		return _values[&"picture_height"]
## As many pictures as the screen can show, instead of 60 a second.
var has_free_frame_rate: bool:
	set(value):
		_change(&"has_free_frame_rate", value)
	get:
		return _values[&"has_free_frame_rate"]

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
	&"picture_height": USUAL_PICTURE_HEIGHT,
	&"has_free_frame_rate": false,
}


## The language a new player is greeted in, from the computer's own, like "tr_TR".
static func language_for(locale: String) -> String:
	var spoken := locale.left(2)
	return spoken if spoken in LANGUAGES else FOREIGN_LANGUAGE


## What can be seen on a screen of this height. The smallest is always there.
static func picture_heights_on(screen_height: int) -> Array[int]:
	return PICTURE_HEIGHTS.filter(func(height: int) -> bool:
		return height <= maxi(screen_height, PICTURE_HEIGHTS[0]))


## What a new player begins with.
static func picture_height_for(screen_height: int) -> int:
	return mini(picture_heights_on(screen_height).back(), USUAL_PICTURE_HEIGHT)


static func _nearest_picture_height(wanted: int) -> int:
	var nearest := PICTURE_HEIGHTS[0]
	for height in PICTURE_HEIGHTS:
		if absi(height - wanted) < absi(nearest - wanted):
			nearest = height
	return nearest


func _change(choice: StringName, value: Variant) -> void:
	if _values[choice] == value:
		return
	_values[choice] = value
	changed.emit()
