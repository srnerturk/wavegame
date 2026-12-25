class_name Shop
extends RefCounted
## One visit's offers. Items get pricier in later shops, hearts only on harder levels.

const MAX_OFFERS := 4
const HEART_PRICE := 1000
const MAX_HEARTS := 2
const REROLL_PRICE := 500


class Offer:
	extends RefCounted

	var item: Item
	var price: int
	var is_sold := false


var offers: Array[Offer]:
	get:
		return _offers

## Doubles with every reroll of the same visit.
var reroll_price: int:
	get:
		return _reroll_price

var heart_price: int:
	get:
		return _heart_price

var _wallet: Wallet
var _hearts: Hearts
var _inventory: Inventory
var _offers: Array[Offer] = []
var _hearts_sold := 0
var _random: RandomSource
var _price_factor: float
## Everything it may offer.
var _items: Array[Item]
var _reroll_price := REROLL_PRICE
var _heart_price: int


func _init(
	wallet: Wallet, hearts: Hearts, inventory: Inventory, random: RandomSource, price_factor: float,
	items: Array[Item] = ItemCatalog.all(), heart_price_factor := 1.0
) -> void:
	_wallet = wallet
	_hearts = hearts
	_inventory = inventory
	_random = random
	_price_factor = price_factor
	_items = items
	_heart_price = roundi(HEART_PRICE * heart_price_factor)
	for item in ItemCatalog.pick_unowned(items, inventory, MAX_OFFERS, random):
		_offers.append(_offer(item))


func can_buy(offer: Offer) -> bool:
	return not offer.is_sold and _wallet.balance >= offer.price


func buy(offer: Offer) -> bool:
	if offer.is_sold or not _wallet.try_spend(offer.price):
		return false
	offer.is_sold = true
	_inventory.add(offer.item)
	return true


func can_reroll() -> bool:
	return _wallet.balance >= _reroll_price and not _find_new_items().is_empty()


## Puts new items in the place of those not sold, as long as there are any.
func reroll() -> bool:
	if not can_reroll():
		return false
	_wallet.try_spend(_reroll_price)
	_reroll_price *= 2
	var fresh := _find_new_items()
	for index in _offers.size():
		if not _offers[index].is_sold and not fresh.is_empty():
			_offers[index] = _offer(fresh.pop_at(_random.pick_index(fresh.size())))
	return true


func can_buy_heart() -> bool:
	return not _hearts.is_full and _hearts_sold < MAX_HEARTS and _wallet.balance >= _heart_price


func buy_heart() -> bool:
	if not can_buy_heart():
		return false
	_wallet.try_spend(_heart_price)
	_hearts_sold += 1
	_hearts.heal(1)
	return true


func _find_new_items() -> Array[Item]:
	if _offers.all(func(offer: Offer) -> bool: return offer.is_sold):
		return []
	return ItemCatalog.unowned(_items, _inventory).filter(func(item: Item) -> bool:
		return _offers.all(func(offer: Offer) -> bool: return offer.item.id != item.id))


func _offer(item: Item) -> Offer:
	var offer := Offer.new()
	offer.item = item
	offer.price = roundi(item.price * _price_factor)
	return offer
