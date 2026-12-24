class_name RunEndScreen
extends CanvasLayer
## Sums up a finished run and offers the next one.

signal retried

@onready var _title: Label = %Title
@onready var _score: Label = %Score
@onready var _room: Label = %Room
@onready var _items: Label = %Items
@onready var _retry: Button = %Retry


func _ready() -> void:
	hide()
	_retry.pressed.connect(retried.emit)


func show_result(run: RunSession) -> void:
	_title.text = "RUN_WON" if run.did_win else "RUN_LOST"
	_score.text = tr("RUN_SCORE") % run.total_score
	_room.text = tr("RUN_ROOM") % run.room_number
	_items.text = _describe_items(run.inventory.items)
	show()
	_retry.grab_focus()


func _describe_items(items: Array[Item]) -> String:
	if items.is_empty():
		return tr("RUN_NO_ITEMS")
	var names := PackedStringArray()
	for item in items:
		names.append(tr(ItemCard.name_key(item)))
	return tr("RUN_ITEMS") % ", ".join(names)
