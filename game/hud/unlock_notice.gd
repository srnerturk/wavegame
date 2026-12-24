class_name UnlockNotice
extends PanelContainer
## Slides in with the picture of what the player has just got, and goes by itself.

const SECONDS := 4.0
const SLIDE_SECONDS := 0.35
const WIDTH := 480.0
const PICTURE_SIZE := 96.0
const FLARE := Color(2.2, 2.0, 1.6)

var _title: String
var _picture: StringName
var _name: String


static func of_goal(goal: Goal) -> UnlockNotice:
	return _create("UNLOCKED", goal.unlocks, ItemCard.key_of(goal.unlocks))


## No item means gold.
static func of_find(item: Item) -> UnlockNotice:
	if item:
		return _create("FOUND", item.id, ItemCard.name_key(item))
	return _create("FOUND", &"points", "REWARD_POINTS")


static func _create(title: String, picture: StringName, name_key: String) -> UnlockNotice:
	var notice := UnlockNotice.new()
	notice._title = title
	notice._picture = picture
	notice._name = name_key
	return notice


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.x = WIDTH
	add_theme_stylebox_override("panel", get_theme_stylebox("normal", "Card"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	add_child(row)
	row.add_child(ItemCard.create_picture(_picture, PICTURE_SIZE))
	var texts := VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(texts)
	texts.add_child(_text(_title, 28, &""))
	texts.add_child(_text(_name, 42, &"CardName"))
	_appear()


func _text(key: String, size_of_letters: int, variation: StringName) -> Label:
	var label := Label.new()
	label.text = key
	label.theme_type_variation = variation
	label.add_theme_font_size_override("font_size", size_of_letters)
	return label


## The box it stands in decides its place, so it unfolds instead of moving.
func _appear() -> void:
	pivot_offset = Vector2(WIDTH, 0.0)
	scale.x = 0.0
	modulate = FLARE
	var tween := create_tween().set_ignore_time_scale(true)
	tween.tween_property(self, "scale:x", 1.0, SLIDE_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate", Color.WHITE, SLIDE_SECONDS * 2.0)
	tween.tween_property(self, "modulate:a", 0.0, SLIDE_SECONDS).set_delay(SECONDS - SLIDE_SECONDS * 3.0)
	tween.tween_callback(queue_free)
