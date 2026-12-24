class_name SwordSelectScreen
extends CanvasLayer
## Lets the player pick the sword for the next run.

signal chosen(sword: SwordResource)
signal cancelled

const CARD_SCENE := preload("res://game/shop/item_card.tscn")

@onready var _cards: HBoxContainer = %Cards


func _ready() -> void:
	hide()


func open(swords: Array[SwordResource], progress: Progress) -> void:
	for sword in swords:
		var card: ItemCard = CARD_SCENE.instantiate()
		card.pressed.connect(_on_card_pressed.bind(sword))
		_cards.add_child(card)
		if progress.is_unlocked(sword.id):
			card.show_sword(sword)
		else:
			var goal := GoalCatalog.opening(sword.id)
			card.show_locked_sword(sword, goal, progress.tally_of(goal))
	show()
	(_cards.get_child(0) as ItemCard).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cancelled.emit()


func _on_card_pressed(sword: SwordResource) -> void:
	hide()
	chosen.emit(sword)
