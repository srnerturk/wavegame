extends GutTest

var wallet: Wallet
var hearts: Hearts
var inventory: Inventory


func before_each() -> void:
	wallet = Wallet.new()
	hearts = Hearts.new(5)
	inventory = Inventory.new()


func _open(price_factor: float = 1.0) -> Shop:
	return Shop.new(wallet, hearts, inventory, ScriptedRandom.new(), price_factor)


func test_offers_four_different_items() -> void:
	var ids := {}
	for offer in _open().offers:
		ids[offer.item.id] = true
	assert_eq(ids.size(), 4)


func test_does_not_offer_owned_items() -> void:
	var catalog := ItemCatalog.all()
	for item in catalog.slice(0, catalog.size() - 3):
		inventory.add(item)
	var offers := _open().offers
	assert_eq(offers.size(), 3)
	for offer in offers:
		assert_false(inventory.has(offer.item.id))


func test_the_price_factor_applies_to_items_only() -> void:
	var shop := _open(1.5)
	for offer in shop.offers:
		assert_eq(offer.price, roundi(offer.item.price * 1.5))
	wallet.earn(1000)
	hearts.take_hit()
	assert_true(shop.buy_heart())
	assert_eq(wallet.balance, 0)


func test_buying_moves_the_item_to_the_inventory() -> void:
	var shop := _open()
	var offer := shop.offers[0]
	wallet.earn(offer.price * 2)
	assert_true(shop.buy(offer))
	assert_true(offer.is_sold)
	assert_true(inventory.has(offer.item.id))
	assert_eq(wallet.balance, offer.price)
	assert_false(shop.buy(offer), "sold out")
	assert_eq(wallet.balance, offer.price)


func test_an_unaffordable_purchase_changes_nothing() -> void:
	var shop := _open()
	assert_false(shop.buy(shop.offers[0]))
	assert_false(shop.offers[0].is_sold)
	assert_false(inventory.has(shop.offers[0].item.id))


func test_sells_at_most_two_hearts() -> void:
	wallet.earn(5000)
	for i in 3:
		hearts.take_hit()
	var shop := _open()
	assert_true(shop.buy_heart())
	assert_true(shop.buy_heart())
	assert_false(shop.buy_heart())
	assert_eq(hearts.current, 4)
	assert_eq(wallet.balance, 3000)


func test_sells_no_heart_to_the_healthy() -> void:
	wallet.earn(5000)
	assert_false(_open().buy_heart())
	assert_eq(wallet.balance, 5000)


func _ids(shop: Shop) -> Array:
	return shop.offers.map(func(offer: Shop.Offer) -> StringName: return offer.item.id)


func test_a_reroll_replaces_whatever_is_not_sold() -> void:
	wallet.earn(20000)
	var shop := _open(1.5)
	shop.buy(shop.offers[1])
	var before := _ids(shop)
	assert_true(shop.reroll())
	var after := _ids(shop)
	assert_eq(after.size(), 4)
	assert_eq(after[1], before[1], "the sold one stays")
	for index: int in [0, 2, 3]:
		assert_does_not_have(before, after[index])
		assert_eq(shop.offers[index].price, roundi(shop.offers[index].item.price * 1.5))


func test_every_reroll_costs_twice_as_much() -> void:
	wallet.earn(1600)
	var shop := _open()
	assert_eq(shop.reroll_price, 500)
	assert_true(shop.reroll())
	assert_eq(wallet.balance, 1100)
	assert_eq(shop.reroll_price, 1000)
	assert_true(shop.reroll())
	assert_eq(wallet.balance, 100)
	assert_false(shop.reroll())
	assert_eq(wallet.balance, 100)


func test_there_is_no_reroll_without_anything_new() -> void:
	wallet.earn(5000)
	var catalog := ItemCatalog.all()
	for item in catalog.slice(0, catalog.size() - 4):
		inventory.add(item)
	var shop := _open()
	assert_false(shop.can_reroll())
	assert_false(shop.reroll())
	assert_eq(wallet.balance, 5000)
