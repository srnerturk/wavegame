class_name ChapterScreen
extends MenuScreen
## Lets the player pick the chapter to play. What is still locked tells how to open it.

signal chosen(chapter: StringName)

const CARD_SCENE := preload("res://game/shop/item_card.tscn")

@onready var _cards: HBoxContainer = %Cards


func open_for(progress: Progress) -> void:
	for card in _cards.get_children():
		_cards.remove_child(card)
		card.queue_free()
	var chapters := ChapterCatalog.all()
	for i in chapters.size():
		var card: ItemCard = CARD_SCENE.instantiate()
		card.pressed.connect(chosen.emit.bind(chapters[i].id))
		_cards.add_child(card)
		card.show_chapter(chapters[i], i + 1, progress.is_open(chapters[i]))
	_tie_side_by_side()
	open()


func _first_choice() -> Control:
	return _cards.get_child(0)


## Left and right go round among the cards and lead nowhere else.
func _tie_side_by_side() -> void:
	var cards := _cards.get_children()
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
