class_name HeartsHud
extends Control
## Draws the player's hearts. A lost heart pops before it goes dark.

const SIZE := 26.0
const SPACING := 66.0
const FULL := Color(1.0, 0.35, 0.5)
const EMPTY := Color(0.2, 0.2, 0.3)
const POP_SECONDS := 0.35

var _current := 0
var _maximum := 0
var _pop := 0.0


func show_hearts(current: int, maximum: int) -> void:
	if current == _current and maximum == _maximum:
		return
	if current < _current:
		_pop = 1.0
		create_tween().tween_method(_set_pop, 1.0, 0.0, POP_SECONDS)
	_current = current
	_maximum = maximum
	queue_redraw()


func _draw() -> void:
	for i in _maximum:
		var center := Vector2(SIZE + i * SPACING, SIZE)
		_draw_heart(center, SIZE, FULL if i < _current else EMPTY)
		if i == _current and _pop > 0.0:
			_draw_heart(center, SIZE * (2.0 - _pop), Color(1, 1, 1, _pop))


func _set_pop(value: float) -> void:
	_pop = value
	queue_redraw()


func _draw_heart(center: Vector2, heart_size: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 32:
		var t := TAU * i / 32.0
		var x := 16.0 * pow(sin(t), 3.0)
		var y := 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
		points.append(center + Vector2(x, -y) * heart_size / 16.0)
	draw_colored_polygon(points, color)
