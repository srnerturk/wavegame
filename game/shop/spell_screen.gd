class_name SpellScreen
extends CanvasLayer
## Lets the player learn one spell.

signal chosen(index: int)

const CARD_SCENE := preload("res://game/shop/item_card.tscn")

@onready var _cards: HBoxContainer = %Cards


func _ready() -> void:
	hide()


func open(options: Array[Spell]) -> void:
	for index in options.size():
		var card: ItemCard = CARD_SCENE.instantiate()
		card.pressed.connect(_on_card_pressed.bind(index))
		_cards.add_child(card)
		card.show_spell(options[index])
	show()
	(_cards.get_child(0) as ItemCard).grab_focus()


func _on_card_pressed(index: int) -> void:
	hide()
	chosen.emit(index)
