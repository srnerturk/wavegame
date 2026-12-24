class_name RewardScreen
extends CanvasLayer
## Lets the player take one free thing after a hard room.

signal chosen(index: int)

const CARD_SCENE := preload("res://game/shop/item_card.tscn")

@onready var _cards: HBoxContainer = %Cards


func _ready() -> void:
	hide()


func open(reward: Reward, spell: Spell = null) -> void:
	for index in reward.options.size():
		var card: ItemCard = CARD_SCENE.instantiate()
		card.pressed.connect(_on_card_pressed.bind(index))
		_cards.add_child(card)
		card.show_reward(reward.options[index], spell)
	show()
	(_cards.get_child(0) as ItemCard).grab_focus()


func _on_card_pressed(index: int) -> void:
	hide()
	for card in _cards.get_children():
		card.queue_free()
	chosen.emit(index)
