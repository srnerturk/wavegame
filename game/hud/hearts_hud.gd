class_name HeartsHud
extends HBoxContainer
## The player's hearts: rubies in gold. A lost one leaves its setting cracked and empty.

const RUBY := preload("res://content/interface/ruby.png")
const LOST := preload("res://content/interface/ruby_lost.png")
const SIZE := 74.0
const POP_SCALE := 1.6
const POP_SECONDS := 0.35

var _current := 0


func show_hearts(current: int, maximum: int) -> void:
	if current == _current and maximum == get_child_count():
		return
	while get_child_count() < maximum:
		add_child(_make_heart())
	while get_child_count() > maximum:
		var extra := get_child(-1)
		remove_child(extra)
		extra.queue_free()
	for i in maximum:
		(get_child(i) as TextureRect).texture = RUBY if i < current else LOST
	if current < _current and current < maximum:
		_pop(get_child(current) as TextureRect)
	_current = current


func _make_heart() -> TextureRect:
	var heart := TextureRect.new()
	heart.custom_minimum_size = Vector2.ONE * SIZE
	heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	heart.pivot_offset = heart.custom_minimum_size / 2.0
	heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return heart


func _pop(heart: TextureRect) -> void:
	heart.scale = Vector2.ONE * POP_SCALE
	heart.modulate = Color(2.0, 1.4, 1.4)
	var tween := heart.create_tween().set_parallel()
	tween.tween_property(heart, "scale", Vector2.ONE, POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(heart, "modulate", Color.WHITE, POP_SECONDS)
