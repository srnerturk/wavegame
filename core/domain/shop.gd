class_name Shop
extends RefCounted
## One visit's offers. Items get pricier in later shops, hearts do not.

const MAX_OFFERS := 4
const HEART_PRICE := 1000
const MAX_HEARTS := 2


class Offer:
	extends RefCounted

	var item: Item
	var price: int
	var is_sold := false


var offers: Array[Offer]:
	get:
		return _offers

var _wallet: Wallet
var _hearts: Hearts
var _inventory: Inventory
var _offers: Array[Offer] = []
var _hearts_sold := 0


func _init(
	wallet: Wallet, hearts: Hearts, inventory: Inventory, random: RandomSource, price_factor: float
) -> void:
	_wallet = wallet
	_hearts = hearts
	_inventory = inventory
	for item in ItemCatalog.pick_unowned(inventory, MAX_OFFERS, random):
		var offer := Offer.new()
		offer.item = item
		offer.price = roundi(item.price * price_factor)
		_offers.append(offer)


func can_buy(offer: Offer) -> bool:
	return not offer.is_sold and _wallet.balance >= offer.price


func buy(offer: Offer) -> bool:
	if offer.is_sold or not _wallet.try_spend(offer.price):
		return false
	offer.is_sold = true
	_inventory.add(offer.item)
	return true


func can_buy_heart() -> bool:
	return not _hearts.is_full and _hearts_sold < MAX_HEARTS and _wallet.balance >= HEART_PRICE


func buy_heart() -> bool:
	if not can_buy_heart():
		return false
	_wallet.try_spend(HEART_PRICE)
	_hearts_sold += 1
	_hearts.heal(1)
	return true
