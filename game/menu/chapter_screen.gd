class_name ChapterScreen
extends MenuScreen
## Lets the player pick the chapter and its level. What is still locked tells how to open it.

signal chosen(chapter: StringName, level: int)
signal prologue_chosen

const CARD_SCENE := preload("res://game/shop/item_card.tscn")

var _progress: Progress
## The one whose levels are shown. The buttons above the cards have none.
var _pointed_at: Chapter
## By chapter.
var _levels: Dictionary[StringName, int] = {}

@onready var _cards: HBoxContainer = %Cards
@onready var _pieces: Label = %Pieces
@onready var _level_row: LevelRow = %Levels
@onready var _prologue: Button = %Prologue
@onready var _back: Button = %Back


func _ready() -> void:
	super()
	_level_row.asked_for.connect(_choose_level)
	_prologue.pressed.connect(prologue_chosen.emit)
	_back.pressed.connect(close)
	for button: Button in [_prologue, _back]:
		button.focus_entered.connect(_point_at_nothing)
		button.mouse_entered.connect(button.grab_focus)


func open_for(progress: Progress) -> void:
	_progress = progress
	_pieces.text = tr("SUN_PIECES") % [progress.sun_pieces, Story.SUN_PIECES]
	for card in _cards.get_children():
		_cards.remove_child(card)
		card.queue_free()
	var chapters := ChapterCatalog.all()
	for i in chapters.size():
		var chapter := chapters[i]
		_levels[chapter.id] = progress.open_level(chapter)
		var card: ItemCard = CARD_SCENE.instantiate()
		card.pressed.connect(func() -> void: chosen.emit(chapter.id, _levels[chapter.id]))
		card.focus_entered.connect(_point_at.bind(chapter))
		card.mouse_entered.connect(card.grab_focus)
		card.gui_input.connect(_on_card_input)
		_cards.add_child(card)
		card.show_chapter(chapter, i + 1, progress.is_open(chapter))
	_tie_side_by_side()
	open()


func _first_choice() -> Control:
	return _cards.get_child(0)


func _point_at(chapter: Chapter) -> void:
	_pointed_at = chapter
	if _progress.is_open(chapter):
		var level := _levels[chapter.id]
		_level_row.show_level(level, _progress.open_level(chapter))
		_level_row.show_reward(LevelRewards.of(chapter.id, level), level <= _progress.beaten_level(chapter))
	else:
		_level_row.show_nothing()


func _point_at_nothing() -> void:
	_pointed_at = null
	_level_row.show_nothing()


func _on_card_input(event: InputEvent) -> void:
	if MenuScreen.is_step(event, "ui_up"):
		_choose_level(_levels[_pointed_at.id] + 1)
	elif MenuScreen.is_step(event, "ui_down"):
		_choose_level(_levels[_pointed_at.id] - 1)


func _choose_level(level: int) -> void:
	if _pointed_at == null or not _progress.is_open(_pointed_at):
		return
	var wanted := clampi(level, 1, _progress.open_level(_pointed_at))
	if wanted == _levels[_pointed_at.id]:
		return
	_levels[_pointed_at.id] = wanted
	_point_at(_pointed_at)
	ScreenBoard.play(RunSounds.MOVE)


## Left and right go round among the prologue, the cards and the way back, and lead nowhere else.
func _tie_side_by_side() -> void:
	var cards: Array[Node] = [_prologue]
	cards.append_array(_cards.get_children())
	cards.append(_back)
	for i in cards.size():
		var card: Control = cards[i]
		var before := card.get_path_to(cards[i - 1])
		var after := card.get_path_to(cards[(i + 1) % cards.size()])
		card.focus_neighbor_left = before
		card.focus_previous = before
		card.focus_neighbor_right = after
		card.focus_next = after
		card.focus_neighbor_top = ^"."
		card.focus_neighbor_bottom = ^"."
	# They stand above the first and the last card.
	_prologue.focus_neighbor_bottom = _prologue.get_path_to(cards[1])
	_back.focus_neighbor_bottom = _back.get_path_to(cards[-2])
