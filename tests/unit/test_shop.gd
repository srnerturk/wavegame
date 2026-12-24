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
	inventory.add(ItemCatalog.find(ItemCatalog.MIRROR_SHARD))
	inventory.add(ItemCatalog.find(ItemCatalog.FORKED_LIGHT))
	inventory.add(ItemCatalog.find(ItemCatalog.ICE_CORE))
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
