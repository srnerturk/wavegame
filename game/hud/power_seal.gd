class_name PowerSeal
extends Control
## The small medal of an owned item. It flares up whenever the item does something.

const SIDE := 58.0
const SOCKET_SIDE := 84.0
const ICON_SIDE := 36.0
const GLOW_SIDE := 120.0
const FLARE_SECONDS := 0.55
const FLARE_SCALE := 1.22
const RESTING := Color(0.8, 0.8, 0.86)
const SOCKET := preload("res://content/interface/socket.png")
const HALO := preload("res://game/hud/halo.tres")
const LIGHTS: Dictionary[StringName, Color] = {
	&"ice": Color(0.55, 0.85, 1.0),
	&"ember": Color(1.0, 0.82, 0.45),
	&"rose": Color(1.0, 0.6, 0.75),
	&"violet": Color(0.78, 0.6, 1.0),
	&"gold": Color(1.0, 0.86, 0.5),
}

var _light: Color
var _glow: TextureRect
var _icon: TextureRect
var _flaring: Tween


static func create(item: Item) -> PowerSeal:
	var seal := PowerSeal.new()
	seal.custom_minimum_size = Vector2.ONE * SIDE
	seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal._light = LIGHTS[ItemCard.HUES.get(item.id, &"gold")]
	seal._glow = seal._add(&"Glow", HALO, GLOW_SIDE)
	seal._add(&"Socket", SOCKET, SOCKET_SIDE)
	seal._icon = seal._add(&"Icon", ItemCard.picture_of(item.id), ICON_SIDE)
	seal._rest()
	return seal


func flare() -> void:
	if _flaring:
		_flaring.kill()
	_glow.modulate = _light
	_icon.self_modulate = Color.WHITE
	_icon.scale = Vector2.ONE * FLARE_SCALE
	_flaring = create_tween().set_parallel().set_ignore_time_scale(true)
	_flaring.tween_property(_glow, "modulate:a", 0.0, FLARE_SECONDS).set_ease(Tween.EASE_IN)
	_flaring.tween_property(_icon, "scale", Vector2.ONE, FLARE_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_flaring.tween_property(_icon, "self_modulate", RESTING, FLARE_SECONDS)


func _rest() -> void:
	_glow.modulate = Color(_light, 0.0)
	_icon.self_modulate = RESTING


func _add(part: StringName, texture: Texture2D, side: float) -> TextureRect:
	var picture := TextureRect.new()
	picture.name = part
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.size = Vector2.ONE * side
	picture.position = Vector2.ONE * (SIDE - side) / 2.0
	picture.pivot_offset = picture.size / 2.0
	add_child(picture)
	return picture
