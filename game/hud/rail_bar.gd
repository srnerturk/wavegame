class_name RailBar
extends Control
## How far something has come, as light that fills a forged rail.

const FRAME := preload("res://content/interface/rail.png")
const LIGHT := preload("res://content/interface/rail_light.png")
const HEIGHT := 32.0
const ENDS := Vector2(28, 16)
## Where the light begins and ends inside the frame.
const INSET := 14.0

## From 0 to 1.
var ratio := 0.0:
	set(value):
		ratio = clampf(value, 0.0, 1.0)
		_fill()

var _window := Control.new()
var _light := _panel(LIGHT)


static func create(width: float, p_ratio: float) -> RailBar:
	var bar := RailBar.new()
	bar.custom_minimum_size = Vector2(width, HEIGHT)
	bar.ratio = p_ratio
	return bar


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var frame := _panel(FRAME)
	add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_window.clip_contents = true
	_window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_window)
	_window.add_child(_light)
	resized.connect(_fill)


## The light keeps its shape, only less of it is seen.
func _fill() -> void:
	_light.size = size
	_window.size = Vector2(INSET + (size.x - 2.0 * INSET) * ratio if ratio > 0.0 else 0.0, size.y)


func _panel(picture: Texture2D) -> Panel:
	var box := ForgedBox.new()
	box.picture = picture
	box.ends = ENDS
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", box)
	return panel
