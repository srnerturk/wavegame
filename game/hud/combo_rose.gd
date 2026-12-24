class_name ComboRose
extends Control
## A round window for the combo. Its petals go out one by one as the time runs out.

const PETAL := preload("res://content/interface/petal.png")
const PETALS := 12
## The size its picture was made for.
const FULL_SIZE := 280.0
const PETAL_SIZE := Vector2(32, 48)
## From the middle of the window to the middle of a petal.
const PETAL_DISTANCE := 76.5
const POP_SCALE := 1.18
const POP_SECONDS := 0.2
const FADE_SECONDS := 0.25

var lit_petals := 0

var _color := Color.WHITE
var _shown_multiplier := 1
var _fade: Tween

@onready var _number: Label = %Number
@onready var _halo: CanvasItem = $Halo


func _ready() -> void:
	hide()


func show_combo(multiplier: int, time_left_ratio: float, color: Color) -> void:
	if (multiplier > 1) != (_shown_multiplier > 1):
		_come_or_go(multiplier > 1)
	if multiplier > _shown_multiplier:
		_pop()
	_shown_multiplier = multiplier
	if multiplier == 1:
		return
	_number.text = "×%d" % multiplier
	_halo.modulate = Color(color, 0.35)
	var lit := ceili(time_left_ratio * PETALS)
	if lit != lit_petals or color != _color:
		lit_petals = lit
		_color = color
		queue_redraw()


func _draw() -> void:
	var share := size.x / FULL_SIZE
	for i in lit_petals:
		var way := TAU * (i + 0.5) / PETALS
		draw_set_transform(size / 2.0 + Vector2.UP.rotated(way) * PETAL_DISTANCE * share, way, Vector2.ONE * share)
		draw_texture_rect(PETAL, Rect2(-PETAL_SIZE / 2.0, PETAL_SIZE), false, _color)


func _come_or_go(is_coming: bool) -> void:
	if _fade:
		_fade.kill()
	_fade = create_tween()
	if is_coming:
		show()
		modulate.a = 0.0
		_fade.tween_property(self, "modulate:a", 1.0, FADE_SECONDS)
	else:
		lit_petals = 0
		queue_redraw()
		_fade.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
		_fade.tween_callback(hide)


func _pop() -> void:
	scale = Vector2.ONE * POP_SCALE
	create_tween().tween_property(self, "scale", Vector2.ONE, POP_SECONDS)
