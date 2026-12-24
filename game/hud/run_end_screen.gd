class_name RunEndScreen
extends CanvasLayer
## Sums up a finished run and offers the next one.

signal retried
signal sword_change_requested

const PICTURE_SIZE := 104.0

@onready var _title: Label = %Title
@onready var _score: Label = %Score
@onready var _room: Label = %Room
@onready var _items: HFlowContainer = %Items
@onready var _retry: Button = %Retry
@onready var _change_sword: Button = %ChangeSword


func _ready() -> void:
	hide()
	_retry.pressed.connect(retried.emit)
	_change_sword.pressed.connect(sword_change_requested.emit)


func show_result(run: RunSession) -> void:
	_title.text = "RUN_WON" if run.did_win else "RUN_LOST"
	_score.text = tr("RUN_SCORE") % run.total_score
	_room.text = _describe_end(run)
	_show_items(run.inventory.items)
	show()
	_retry.grab_focus()


func _describe_end(run: RunSession) -> String:
	if run.did_win:
		return tr("RUN_BOSS_SLAIN")
	return tr("RUN_BOSS_REACHED") if run.is_boss_fight else tr("RUN_ROOM") % run.room_number


func _show_items(items: Array[Item]) -> void:
	_items.visible = not items.is_empty()
	for item in items:
		var picture := TextureRect.new()
		picture.texture = ItemCard.picture_of(item.id)
		picture.tooltip_text = ItemCard.name_key(item)
		picture.custom_minimum_size = Vector2.ONE * PICTURE_SIZE
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_items.add_child(picture)
