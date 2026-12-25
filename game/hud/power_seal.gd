class_name PowerSeal
extends Medal
## The small medal of an item or a boon of this run. It flares up whenever its power does something.

const SIDE := 58.0
const FLARE_SECONDS := 0.55
const FLARE_SCALE := 1.22
const RESTING := Color(0.8, 0.8, 0.86)
## A gift of the candle maker never stops glowing.
const BOON_GLOW := 0.4

var _resting_glow := 0.0
var _flaring: Tween


static func of_item(item: Item) -> PowerSeal:
	return _create(item.id, 0.0)


static func of_boon(boon: Boon) -> PowerSeal:
	return _create(boon.id, BOON_GLOW)


static func _create(id: StringName, resting_glow: float) -> PowerSeal:
	var seal := PowerSeal.new()
	seal._build(ItemCard.picture_of(id), Keepsake.light_of(id), SIDE)
	seal._resting_glow = resting_glow
	seal._rest()
	return seal


func flare() -> void:
	if _flaring:
		_flaring.kill()
	_glow.modulate = _light
	_icon.self_modulate = Color.WHITE
	_icon.scale = Vector2.ONE * FLARE_SCALE
	_flaring = create_tween().set_parallel().set_ignore_time_scale(true)
	_flaring.tween_property(_glow, "modulate:a", _resting_glow, FLARE_SECONDS).set_ease(Tween.EASE_IN)
	_flaring.tween_property(_icon, "scale", Vector2.ONE, FLARE_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_flaring.tween_property(_icon, "self_modulate", RESTING, FLARE_SECONDS)


func _rest() -> void:
	_glow.modulate = Color(_light, _resting_glow)
	_icon.self_modulate = RESTING
