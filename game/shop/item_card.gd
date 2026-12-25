class_name ItemCard
extends Button
## One thing to pick: an item, a heart, a sword or a chapter.

const FRAME := preload("res://content/interface/card.png")
const FRAME_LIT := preload("res://content/interface/card_lit.png")
const GLASS_PATH := "res://content/interface/glass_%s.png"
## The colour of the window behind a picture. Whatever is not here stands before gold.
const HUES: Dictionary[StringName, StringName] = {
	ItemCatalog.MIRROR_SHARD: &"ice",
	ItemCatalog.ICE_CORE: &"ice",
	ItemCatalog.BRITTLE_ICE: &"ice",
	ItemCatalog.WIND_BOOTS: &"ice",
	ItemCatalog.EMBER_SEED: &"ember",
	ItemCatalog.TRAP_MASTER: &"ember",
	ItemCatalog.LAST_BREATH: &"rose",
	ItemCatalog.FORKED_LIGHT: &"violet",
	ItemCatalog.CHAIN_SPARK: &"violet",
	ItemCatalog.ECHO: &"violet",
	ItemCatalog.BLACK_HOLE: &"violet",
	ItemCatalog.BLIND_SPOT: &"violet",
	Spell.ICE_WAVE: &"ice",
	Spell.FLAME_WAVE: &"ember",
	ChapterCatalog.FADING_CATHEDRAL: &"ember",
	ChapterCatalog.FROZEN_RAMPARTS: &"ice",
	ChapterCatalog.SUNKEN_LIBRARY: &"gold",
	ChapterCatalog.BROKEN_PALACE: &"violet",
	ItemCatalog.GOLEM_HEART: &"ember",
	ItemCatalog.WOLF_FANG: &"ice",
	ItemCatalog.TWIN_SHADOW: &"violet",
	ItemCatalog.KINGS_SEAL: &"rose",
	&"heart": &"rose",
}
const SWORD_HUE := &"violet"
const OPEN := Color.WHITE
const TOO_DEAR := Color(0.62, 0.62, 0.7)
## Readable, but plainly not to be had yet.
const LOCKED := Color(0.78, 0.78, 0.84)
const PRICE_COLOR := Color(1.0, 0.82, 0.45)
const TOO_DEAR_COLOR := Color(1.0, 0.4, 0.34)
const GLOW_ALPHA := 0.55
const GLOW_SECONDS := 0.18
const REACTION_COLORS: Dictionary[StringName, Color] = {
	Spell.ICE_WAVE: Color(0.6, 0.85, 1.0),
	Spell.FLAME_WAVE: Color(1.0, 0.86, 0.5),
}
const MOVE_KEYS: Dictionary[Boon.Move, String] = {
	Boon.Move.NONE: "BOON_RARE",
	Boon.Move.FINISHER: "BOON_MOVE_FINISHER",
	Boon.Move.DASH: "BOON_MOVE_DASH",
	Boon.Move.THROW: "BOON_MOVE_THROW",
	Boon.Move.SPECIAL: "BOON_MOVE_SPECIAL",
}
const RAYS := preload("res://content/interface/card_rays.png")
## How far the rays of a rare card reach beyond its sides.
const RAYS_REACH := 70.0
const RARE_GLOW := 0.35
const RAYS_DIM := Color(0.72, 0.72, 0.78)
const RAYS_BRIGHT := Color(1.35, 1.25, 1.05)
const BREATH_SECONDS := 1.3
const PICTURE_PATH := "res://content/icons/%s.png"

var _is_pointed_at := false
var _glowing: Tween
## What is left of the glow while the card is not chosen.
var _resting_glow := 0.0

@onready var _glow: TextureRect = $Glow
@onready var _glass: TextureRect = $Glass
@onready var _frame: TextureRect = $Frame
@onready var _window: Control = $Window
@onready var _name: Label = %Name
@onready var _picture: TextureRect = %Picture
@onready var _effect: Label = %Effect
@onready var _price: Label = %Price
@onready var _purse: TextureRect = %Purse


func _ready() -> void:
	focus_entered.connect(_refresh_light)
	focus_exited.connect(_refresh_light)
	mouse_entered.connect(_on_pointed_at.bind(true))
	mouse_exited.connect(_on_pointed_at.bind(false))


static func name_key(item: Item) -> String:
	return "ITEM_" + String(item.id).to_upper()


## An item that reacts with the learned spell tells about that instead.
static func effect_key(item: Item, spell: Spell) -> String:
	if spell and Reactions.exists(spell.id, item.id):
		return name_key(item) + "_WITH_" + String(spell.id).to_upper()
	return name_key(item) + "_EFFECT"


static func picture_of(id: StringName) -> Texture2D:
	return load(PICTURE_PATH % id)


static func chapter_key(chapter: Chapter) -> String:
	return "CHAPTER_" + String(chapter.id).to_upper()


static func create_picture(content_id: StringName, side: float) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = picture_of(content_id)
	picture.tooltip_text = Keepsake.name_key(content_id)
	picture.custom_minimum_size = Vector2.ONE * side
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	return picture


func show_offer(offer: Shop.Offer, can_buy: bool, spell: Spell = null) -> void:
	var key := name_key(offer.item)
	_show_picture(offer.item.id)
	_show(key, _tell_effect(offer.item, spell), "SHOP_SOLD" if offer.is_sold else CountLabel.written(offer.price), can_buy)
	_purse.visible = not offer.is_sold
	_mark_affordable(can_buy or offer.is_sold)


## A free pick. No item means points instead.
func show_reward(item: Item, spell: Spell = null) -> void:
	if item:
		var key := name_key(item)
		_show_picture(item.id)
		_show(key, _tell_effect(item, spell), "REWARD_FREE", true)
	else:
		_show_picture(&"points")
		_show("REWARD_POINTS", "REWARD_POINTS_EFFECT", CountLabel.written(Reward.CONSOLATION_POINTS), true)
		_purse.show()


func show_spell(spell: Spell) -> void:
	var key := "SPELL_" + String(spell.id).to_upper()
	_show_picture(spell.id)
	_show(key, key + "_EFFECT", "SPELL_KEY", true)


func show_sword(sword: SwordResource) -> void:
	var key := "SWORD_" + String(sword.id).to_upper()
	_show(key, key + "_STYLE", key + "_SPECIAL", true)
	_show_model(SwordPreview.create(sword))


## Only its outline, and what it takes to open it.
func show_locked_sword(sword: SwordResource, goal: Goal, tally: int) -> void:
	var count := GoalRow.count_of(goal, tally) if goal.target > 1 else "LOCKED"
	_show(Keepsake.name_key(sword.id), GoalRow.key_of(goal), count, false)
	modulate = LOCKED
	_show_model(SwordPreview.create(sword).as_silhouette())


## A weapon that has to be put together first.
func show_sword_in_parts(sword: SwordResource, found: int, needed: int) -> void:
	var key := Keepsake.name_key(sword.id)
	_show(key, key + "_WAY", "%d / %d" % [found, needed], false)
	modulate = LOCKED
	_show_model(SwordPreview.create(sword).as_silhouette())


## Its colour tells the element, its last line the move it goes with.
func show_boon(boon: Boon) -> void:
	_picture.texture = picture_of(boon.id)
	_show_glass(Keepsake.hue_of(boon.id))
	_show(Keepsake.name_key(boon.id), Keepsake.effect_key(boon.id), MOVE_KEYS[boon.move], true)
	_effect.add_theme_color_override("font_color", Keepsake.light_of(boon.id))
	if boon.is_rare:
		_crown_with_rays()


func show_chapter(chapter: Chapter, number: int, is_open: bool) -> void:
	var key := chapter_key(chapter)
	_show_picture(chapter.id)
	if is_open:
		_show(key, key + "_STORY", tr("CHAPTER_NUMBER") % number, true)
	else:
		_show(key, _way_in(chapter), "LOCKED", false)
		modulate = LOCKED


## What opens a locked chapter: a goal, or the boss of the chapter before.
func _way_in(chapter: Chapter) -> String:
	if chapter.opened_after.is_empty():
		return GoalRow.key_of(GoalCatalog.find(chapter.opened_by))
	return "BEAT_" + String(ChapterCatalog.find(chapter.opened_after).boss).to_upper()


func show_heart(price: int, can_buy: bool) -> void:
	_show_picture(&"heart")
	_show("HEART", "HEART_EFFECT", CountLabel.written(price), can_buy)
	_purse.show()
	_mark_affordable(can_buy)


## A reaction with the learned spell has a colour of its own.
func _tell_effect(item: Item, spell: Spell) -> String:
	if spell and Reactions.exists(spell.id, item.id):
		_effect.add_theme_color_override("font_color", REACTION_COLORS[spell.id])
	return effect_key(item, spell)


func _crown_with_rays() -> void:
	var rays := TextureRect.new()
	rays.name = "Rays"
	rays.texture = RAYS
	rays.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rays)
	move_child(rays, _glow.get_index() + 1)
	rays.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rays.offset_left = -RAYS_REACH
	rays.offset_right = RAYS_REACH
	rays.modulate = RAYS_DIM
	var breathing := rays.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ignore_time_scale(true)
	breathing.tween_property(rays, "modulate", RAYS_BRIGHT, BREATH_SECONDS)
	breathing.tween_property(rays, "modulate", RAYS_DIM, BREATH_SECONDS)
	_resting_glow = RARE_GLOW
	_refresh_light()


func _show_model(preview: SwordPreview) -> void:
	_show_glass(SWORD_HUE)
	_window.add_child(preview)
	preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picture.hide()


func _show(title: String, effect: String, price: String, can_buy: bool) -> void:
	_name.text = title
	_effect.text = effect
	_price.text = price
	disabled = not can_buy
	modulate = OPEN if can_buy else TOO_DEAR
	_purse.hide()


func _show_picture(id: StringName) -> void:
	_picture.texture = picture_of(id)
	_show_glass(HUES.get(id, &"gold"))


func _show_glass(hue: StringName) -> void:
	_glass.texture = load(GLASS_PATH % hue)


func _mark_affordable(is_affordable: bool) -> void:
	_price.add_theme_color_override("font_color", PRICE_COLOR if is_affordable else TOO_DEAR_COLOR)


func _on_pointed_at(is_pointed_at: bool) -> void:
	_is_pointed_at = is_pointed_at
	_refresh_light()


func _refresh_light() -> void:
	var is_chosen := has_focus() or (_is_pointed_at and not disabled)
	_frame.texture = FRAME_LIT if is_chosen else FRAME
	if _glowing:
		_glowing.kill()
	if not is_inside_tree():
		return
	_glowing = create_tween().set_ignore_time_scale(true)
	_glowing.tween_property(_glow, "modulate:a", GLOW_ALPHA if is_chosen else _resting_glow, GLOW_SECONDS)
