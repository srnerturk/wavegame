class_name RouteRow
extends HBoxContainer
## The way through the chapter: a window for every room, lit once it is won, and the boss behind them.

const WON := preload("res://content/interface/room_won.png")
const HERE := preload("res://content/interface/room_here.png")
const AHEAD := preload("res://content/interface/room_ahead.png")
const BOSS_AHEAD := preload("res://content/interface/boss_ahead.png")
const BOSS_HERE := preload("res://content/interface/boss_here.png")
const ROOM_SIZE := Vector2(28, 48)
const BOSS_SIZE := Vector2(58, 58)


## The number of the room starts at 1.
func show_way(number: int, count: int, is_boss_fight: bool) -> void:
	if get_child_count() != count + 1:
		_build(count)
	for i in count:
		_window(i).texture = WON if is_boss_fight or i + 1 < number else HERE if i + 1 == number else AHEAD
	_window(count).texture = BOSS_HERE if is_boss_fight else BOSS_AHEAD


func _build(count: int) -> void:
	for old in get_children():
		remove_child(old)
		old.queue_free()
	for i in count:
		add_child(_create_window(ROOM_SIZE))
	add_child(_create_window(BOSS_SIZE))


func _window(i: int) -> TextureRect:
	return get_child(i)


func _create_window(shown_size: Vector2) -> TextureRect:
	var window := TextureRect.new()
	window.custom_minimum_size = shown_size
	window.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	window.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return window
