class_name ItemCard
extends Button
## One thing to pick: an item, a heart, a sword or a chapter.

## Readable, but plainly not to be had yet.
const LOCKED_ALPHA := 0.8
const REACTION_COLORS: Dictionary[StringName, Color] = {
	Spell.ICE_WAVE: Color(0.6, 0.85, 1.0),
	Spell.FLAME_WAVE: Color(1.0, 0.86, 0.5),
}
const PICTURE_PATH := "res://content/icons/%s.png"

@onready var _column: VBoxContainer = $Column
@onready var _name: Label = %Name
@onready var _picture: TextureRect = %Picture
@onready var _effect: Label = %Effect
@onready var _price: Label = %Price


static func name_key(item: Item) -> String:
	return "ITEM_" + String(item.id).to_upper()


static func picture_of(id: StringName) -> Texture2D:
	return load(PICTURE_PATH % id)


## The name of a sword or an item.
static func key_of(content_id: StringName) -> String:
	var kind := "ITEM_" if ItemCatalog.find(content_id) else "SWORD_"
	return kind + String(content_id).to_upper()


static func chapter_key(chapter: Chapter) -> String:
	return "CHAPTER_" + String(chapter.id).to_upper()


static func create_picture(content_id: StringName, side: float) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = picture_of(content_id)
	picture.tooltip_text = key_of(content_id)
	picture.custom_minimum_size = Vector2.ONE * side
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	return picture


func show_offer(offer: Shop.Offer, can_buy: bool, spell: Spell = null) -> void:
	var key := name_key(offer.item)
	_picture.texture = picture_of(offer.item.id)
	_show(key, _effect_key(offer.item, spell), "SHOP_SOLD" if offer.is_sold else str(offer.price), can_buy)


## A free pick. No item means points instead.
func show_reward(item: Item, spell: Spell = null) -> void:
	if item:
		var key := name_key(item)
		_picture.texture = picture_of(item.id)
		_show(key, _effect_key(item, spell), "REWARD_FREE", true)
	else:
		_picture.texture = picture_of(&"points")
		_show("REWARD_POINTS", "REWARD_POINTS_EFFECT", str(Reward.CONSOLATION_POINTS), true)


func show_spell(spell: Spell) -> void:
	var key := "SPELL_" + String(spell.id).to_upper()
	_picture.texture = picture_of(spell.id)
	_show(key, key + "_EFFECT", "SPELL_KEY", true)


func show_sword(sword: SwordResource) -> void:
	var key := "SWORD_" + String(sword.id).to_upper()
	_show(key, key + "_STYLE", key + "_SPECIAL", true)
	_show_model(SwordPreview.create(sword))


## Only its outline, and what it takes to open it.
func show_locked_sword(sword: SwordResource, goal: Goal, tally: int) -> void:
	var count := GoalRow.count_of(goal, tally) if goal.target > 1 else "LOCKED"
	_show(key_of(sword.id), GoalRow.key_of(goal), count, false)
	modulate.a = LOCKED_ALPHA
	_show_model(SwordPreview.create(sword).as_silhouette())


func show_chapter(chapter: Chapter, number: int, is_open: bool) -> void:
	var key := chapter_key(chapter)
	_picture.texture = picture_of(chapter.id)
	if is_open:
		_show(key, key + "_STORY", tr("CHAPTER_NUMBER") % number, true)
	else:
		_show(key, GoalRow.key_of(GoalCatalog.find(chapter.opened_by)), "LOCKED", false)
		modulate.a = LOCKED_ALPHA


func show_heart(can_buy: bool) -> void:
	_picture.texture = picture_of(&"heart")
	_show("HEART", "HEART_EFFECT", str(Shop.HEART_PRICE), can_buy)


## An item that reacts with the learned spell tells about that instead.
func _effect_key(item: Item, spell: Spell) -> String:
	var key := name_key(item)
	if spell and Reactions.exists(spell.id, item.id):
		_effect.add_theme_color_override("font_color", REACTION_COLORS[spell.id])
		return key + "_WITH_" + String(spell.id).to_upper()
	return key + "_EFFECT"


func _show_model(preview: SwordPreview) -> void:
	_column.add_child(preview)
	_column.move_child(preview, _picture.get_index())
	_picture.hide()


func _show(title: String, effect: String, price: String, can_buy: bool) -> void:
	_name.text = title
	_effect.text = effect
	_price.text = price
	disabled = not can_buy
	modulate.a = 1.0 if can_buy else 0.45
