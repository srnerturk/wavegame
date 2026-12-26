class_name BoonScreen
extends CanvasLayer
## Lets the player take one gift of the candle maker.

signal chosen(index: int)

const CARD_SCENE := preload("res://game/shop/item_card.tscn")

@onready var _cards: HBoxContainer = %Cards
@onready var _pairs: HBoxContainer = %Pairs


func _ready() -> void:
	add_child(LatePress.new())
	hide()


func open(options: Array[Boon], owned: BoonSet) -> void:
	_clear(_cards)
	_clear(_pairs)
	_pairs.visible = false
	for index in options.size():
		var card: ItemCard = CARD_SCENE.instantiate()
		card.pressed.connect(_on_card_pressed.bind(index))
		_cards.add_child(card)
		card.show_boon(options[index])
		var partner := _partner_of(options[index], owned)
		_pairs.add_child(PairNote.create(partner, options[index]) if partner else PairNote.nothing())
		_pairs.visible = _pairs.visible or partner != null
	MenuScreen.tie_side_by_side(_cards.get_children())
	show()
	(_cards.get_child(0) as ItemCard).grab_focus()


## The boon of the same element that the player already has. Rare ones have none.
func _partner_of(boon: Boon, owned: BoonSet) -> Boon:
	if boon.is_rare:
		return null
	for other in owned.boons:
		if not other.is_rare and other.element == boon.element:
			return other
	return null


func _clear(row: Container) -> void:
	for child in row.get_children():
		row.remove_child(child)
		child.queue_free()


func _on_card_pressed(index: int) -> void:
	hide()
	chosen.emit(index)
