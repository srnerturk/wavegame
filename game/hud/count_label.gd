class_name CountLabel
extends Label
## A number that is easy to read, and lights up when it grows.

const FLARE := Color(1.9, 1.7, 1.4)
const FLARE_SECONDS := 0.35

var _count := 0
var _flare: Tween


## Thousands apart, the way the player's language writes them.
static func written(count: int) -> String:
	var mark := "." if TranslationServer.get_locale().begins_with("tr") else ","
	var digits := str(count)
	for place in range(digits.length() - 3, 0, -3):
		digits = digits.insert(place, mark)
	return digits


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		text = written(_count)


func show_count(count: int) -> void:
	if count > _count and is_inside_tree():
		_light_up()
	_count = count
	text = written(count)


func _light_up() -> void:
	if _flare:
		_flare.kill()
	self_modulate = FLARE
	_flare = create_tween()
	_flare.tween_property(self, "self_modulate", Color.WHITE, FLARE_SECONDS)
