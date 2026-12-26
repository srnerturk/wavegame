class_name Medal
extends Control
## A picture set in a forged ring, with its own light behind it.

const SOCKET := preload("res://content/interface/socket.png")
const CROWNED := preload("res://content/interface/socket_crowned.png")
const HALO := preload("res://game/hud/halo.tres")
## Beside the space it takes. The points of the ring reach beyond that.
const SOCKET_SHARE := 1.45
const ICON_SHARE := 0.88
const GLOW_SHARE := 2.07
const OWNED_GLOW := 0.55
const NEXT_GLOW := 0.3
const LOCKED := Color(0.42, 0.42, 0.54)
const NEXT := Color(0.85, 0.85, 0.92)

var _light: Color
var _glow: TextureRect
var _socket: TextureRect
var _icon: TextureRect


static func of(id: StringName, side: float) -> Medal:
	return create(Keepsake.picture_of(id), Keepsake.light_of(id), side)


static func create(picture: Texture2D, light: Color, side: float) -> Medal:
	var medal := Medal.new()
	medal._build(picture, light, side)
	return medal


func show_owned() -> void:
	_socket.texture = CROWNED
	_icon.self_modulate = Color.WHITE
	_glow.modulate = Color(_light, OWNED_GLOW)


## The one to win now.
func show_next() -> void:
	_socket.texture = SOCKET
	_icon.self_modulate = NEXT
	_glow.modulate = Color(_light, NEXT_GLOW)


func show_locked() -> void:
	_socket.texture = SOCKET
	_icon.self_modulate = LOCKED
	_glow.modulate = Color(_light, 0.0)


## What is set in the ring, for whoever lets it shine.
func picture() -> CanvasItem:
	return _icon


func _build(picture: Texture2D, light: Color, side: float) -> void:
	custom_minimum_size = Vector2.ONE * side
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_light = light
	_glow = _add(&"Glow", HALO, side * GLOW_SHARE)
	_socket = _add(&"Socket", SOCKET, side * SOCKET_SHARE)
	_icon = _add(&"Icon", picture, side * ICON_SHARE)
	_glow.modulate = Color(_light, 0.0)


func _add(part: StringName, texture: Texture2D, side: float) -> TextureRect:
	var picture := TextureRect.new()
	picture.name = part
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.size = Vector2.ONE * side
	picture.position = (custom_minimum_size - picture.size) / 2.0
	picture.pivot_offset = picture.size / 2.0
	add_child(picture)
	return picture
