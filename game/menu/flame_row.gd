class_name FlameRow
extends HBoxContainer
## The steps of a lasting candle, as little flames that burn or wait.

const PETAL := preload("res://content/interface/petal.png")
const FLAME_SIZE := Vector2(18, 27)
const BURNING := Color(1.0, 0.8, 0.38)
const WAITING := Color(0.26, 0.25, 0.34)
const FLARE := Color(2.4, 2.0, 1.4)
const FLARE_SECONDS := 0.6

var _burning := 0


static func create(steps: int) -> FlameRow:
	var row := FlameRow.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 5)
	for i in steps:
		var flame := TextureRect.new()
		flame.texture = PETAL
		flame.custom_minimum_size = FLAME_SIZE
		flame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		flame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		flame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flame.self_modulate = WAITING
		row.add_child(flame)
	return row


func show_burning(count: int) -> void:
	for i in get_child_count():
		(get_child(i) as TextureRect).self_modulate = BURNING if i < count else WAITING
	_burning = count


func flare_up() -> void:
	var newest: TextureRect = get_child(_burning - 1)
	newest.self_modulate = FLARE
	newest.create_tween().set_ignore_time_scale(true).tween_property(newest, "self_modulate", BURNING, FLARE_SECONDS)
