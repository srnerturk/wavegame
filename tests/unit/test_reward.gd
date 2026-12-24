extends GutTest

var inventory: Inventory
var wallet: Wallet


func before_each() -> void:
	inventory = Inventory.new()
	wallet = Wallet.new()


func _reward() -> Reward:
	return Reward.new(wallet, inventory, ScriptedRandom.new())


func test_offers_three_different_unowned_items() -> void:
	inventory.add(ItemCatalog.find(ItemCatalog.MIRROR_SHARD))
	var ids := {}
	for item in _reward().options:
		ids[item.id] = true
	assert_eq(ids.size(), 3)
	assert_false(ids.has(ItemCatalog.MIRROR_SHARD))


func test_the_chosen_item_is_free() -> void:
	var reward := _reward()
	reward.choose(1)
	assert_true(inventory.has(reward.options[1].id))
	assert_eq(inventory.items.size(), 1)
	assert_eq(wallet.balance, 0)


func test_missing_items_become_points() -> void:
	var catalog := ItemCatalog.all()
	for item in catalog.slice(0, catalog.size() - 1):
		inventory.add(item)
	var reward := _reward()
	assert_eq(reward.options.size(), 3)
	assert_not_null(reward.options[0])
	assert_null(reward.options[1])
	reward.choose(1)
	assert_eq(wallet.balance, 2000)


func test_can_be_chosen_only_once() -> void:
	var reward := _reward()
	reward.choose(0)
	reward.choose(1)
	assert_eq(inventory.items.size(), 1)
