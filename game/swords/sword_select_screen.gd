class_name SwordSelectScreen
extends CanvasLayer
## Lets the player pick the sword for the next run, and how the knight is dressed once there is a choice.

signal chosen(sword: SwordResource)
signal cancelled
## Empty for the usual armour.
signal look_chosen(look: StringName)

const CARD_SCENE := preload("res://game/shop/item_card.tscn")

@onready var _cards: HBoxContainer = %Cards
@onready var _looks: LookRow = %Looks


func _ready() -> void:
	hide()
	_looks.chosen.connect(look_chosen.emit)


func open(swords: Array[SwordResource], progress: Progress) -> void:
	for card in _cards.get_children():
		_cards.remove_child(card)
		card.queue_free()
	for sword in swords:
		var card: ItemCard = CARD_SCENE.instantiate()
		card.pressed.connect(_on_card_pressed.bind(sword))
		_cards.add_child(card)
		if progress.is_unlocked(sword.id):
			card.show_sword(sword)
		elif sword.id == LevelRewards.PISTOL:
			card.show_sword_in_parts(sword, progress.parts_found.size(), LevelRewards.PARTS.size())
		else:
			var goal := GoalCatalog.opening(sword.id)
			card.show_locked_sword(sword, goal, progress.tally_of(goal))
	_looks.show_looks(progress.open_looks(), progress.look)
	_tie_looks_to_cards()
	show()
	(_cards.get_child(0) as ItemCard).grab_focus()


func _tie_looks_to_cards() -> void:
	if not _looks.visible:
		return
	for card: Control in _cards.get_children():
		card.focus_neighbor_bottom = card.get_path_to(_looks.worn_choice)
	for look: Control in _looks.choices:
		look.focus_neighbor_top = look.get_path_to(_cards.get_child(0))


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		cancelled.emit()


func _on_card_pressed(sword: SwordResource) -> void:
	hide()
	chosen.emit(sword)
