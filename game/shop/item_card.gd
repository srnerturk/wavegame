class_name ItemCard
extends Button
## One thing to pick: an item, a heart or a sword.

@onready var _column: VBoxContainer = $Column
@onready var _name: Label = %Name
@onready var _effect: Label = %Effect
@onready var _price: Label = %Price


static func name_key(item: Item) -> String:
	return "ITEM_" + String(item.id).to_upper()


func show_offer(offer: Shop.Offer, can_buy: bool) -> void:
	var key := name_key(offer.item)
	_show(key, key + "_EFFECT", "SHOP_SOLD" if offer.is_sold else str(offer.price), can_buy)


## A free pick. No item means points instead.
func show_reward(item: Item) -> void:
	if item:
		var key := name_key(item)
		_show(key, key + "_EFFECT", "REWARD_FREE", true)
	else:
		_show("REWARD_POINTS", "REWARD_POINTS_EFFECT", str(Reward.CONSOLATION_POINTS), true)


func show_sword(sword: SwordResource) -> void:
	var key := "SWORD_" + String(sword.id).to_upper()
	_show(key, key + "_STYLE", key + "_SPECIAL", true)
	var preview := SwordPreview.create(sword)
	_column.add_child(preview)
	_column.move_child(preview, _name.get_index() + 1)


func show_heart(can_buy: bool) -> void:
	_show("HEART", "HEART_EFFECT", str(Shop.HEART_PRICE), can_buy)


func _show(title: String, effect: String, price: String, can_buy: bool) -> void:
	_name.text = title
	_effect.text = effect
	_price.text = price
	disabled = not can_buy
	modulate.a = 1.0 if can_buy else 0.45
