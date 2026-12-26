class_name ShopScreen
extends CanvasLayer
## Shows a shop as cards and buys what the player picks.

signal left(is_hard: bool)
signal item_bought
signal heart_bought
signal rerolled

const CARD_SCENE := preload("res://game/shop/item_card.tscn")

var _shop: Shop
var _wallet: Wallet
## What the player has learned, or null.
var _offer_cards: Dictionary[Shop.Offer, ItemCard] = {}
var _heart_card: ItemCard

@onready var _cards: HBoxContainer = %Cards
@onready var _balance: CountLabel = $Dim/Purse/Balance
@onready var _reroll: Button = %Reroll
@onready var _leave: Button = %Leave
@onready var _leave_hard: Button = %LeaveHard


func _ready() -> void:
	add_child(LatePress.new())
	hide()
	_leave.pressed.connect(_on_leave_pressed.bind(false))
	_leave_hard.pressed.connect(_on_leave_pressed.bind(true))
	_reroll.pressed.connect(_on_reroll_pressed)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _shop:
		_refresh()


func open(shop: Shop, wallet: Wallet, has_hard_way_out: bool = false) -> void:
	_leave_hard.visible = has_hard_way_out
	MenuScreen.tie_side_by_side(_leave.get_parent().get_children())
	_shop = shop
	_wallet = wallet
	_lay_out_cards()
	show()
	_leave.grab_focus()


func _lay_out_cards() -> void:
	_offer_cards.clear()
	for card in _cards.get_children():
		# Out at once: old and new cards side by side would stretch the screen for good.
		_cards.remove_child(card)
		card.queue_free()
	for offer in _shop.offers:
		_offer_cards[offer] = _add_card(_shop.buy.bind(offer), item_bought)
	_heart_card = _add_card(_shop.buy_heart, heart_bought)
	MenuScreen.tie_side_by_side(_cards.get_children())
	_refresh()


func _add_card(purchase: Callable, bought: Signal) -> ItemCard:
	var card: ItemCard = CARD_SCENE.instantiate()
	card.pressed.connect(_on_card_pressed.bind(purchase, bought))
	_cards.add_child(card)
	return card


func _on_card_pressed(purchase: Callable, bought: Signal) -> void:
	if purchase.call():
		bought.emit()
	_refresh()
	if get_viewport().gui_get_focus_owner() == null:
		_leave.grab_focus()


func _refresh() -> void:
	_balance.show_count(_wallet.balance)
	for offer in _offer_cards:
		_offer_cards[offer].show_offer(offer, _shop.can_buy(offer))
	_reroll.text = tr("SHOP_REROLL") % _shop.reroll_price
	_reroll.disabled = not _shop.can_reroll()
	_heart_card.show_heart(_shop.heart_price, _shop.can_buy_heart())


func _on_reroll_pressed() -> void:
	if not _shop.reroll():
		return
	_lay_out_cards()
	rerolled.emit()
	if _reroll.disabled:
		_leave.grab_focus()


func _on_leave_pressed(is_hard: bool) -> void:
	hide()
	left.emit(is_hard)
