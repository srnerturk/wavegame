class_name Reward
extends RefCounted
## A free pick for beating a hard room.

const OPTION_COUNT := 3
const CONSOLATION_POINTS := 2000

## Null stands for points, when there are not enough items left to offer.
var options: Array[Item]:
	get:
		return _options

var _wallet: Wallet
var _inventory: Inventory
var _options: Array[Item]
var _is_chosen := false


func _init(
	wallet: Wallet, inventory: Inventory, random: RandomSource, items: Array[Item] = ItemCatalog.all()
) -> void:
	_wallet = wallet
	_inventory = inventory
	_options = ItemCatalog.pick_unowned(items, inventory, OPTION_COUNT, random)
	_options.resize(OPTION_COUNT)


func choose(index: int) -> void:
	if _is_chosen:
		return
	_is_chosen = true
	if _options[index]:
		_inventory.add(_options[index])
	else:
		_wallet.earn(CONSOLATION_POINTS)
