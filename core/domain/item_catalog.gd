class_name ItemCatalog
extends RefCounted
## Every item the game knows.

const MIRROR_SHARD := &"mirror_shard"
const FORKED_LIGHT := &"forked_light"
const ICE_CORE := &"ice_core"
const EMBER_SEED := &"ember_seed"
const LONG_HORIZON := &"long_horizon"
const WARD_SEAL := &"ward_seal"


static func all() -> Array[Item]:
	return [
		Item.new(MIRROR_SHARD, 3000).with_shape(Mirror.new()),
		Item.new(FORKED_LIGHT, 5000).with_shape(Fork.new()),
		Item.new(ICE_CORE, 1500).with_chill(Chill.new()),
		Item.new(EMBER_SEED, 3000).with_blast(DeathBlast.new()),
		Item.new(LONG_HORIZON, 1500).with_shape(LongReach.new()),
		Item.new(WARD_SEAL, 5000).with_shield(),
	]


static func find(id: StringName) -> Item:
	for item in all():
		if item.id == id:
			return item
	return null


## Picks up to count different items that are not owned yet.
static func pick_unowned(inventory: Inventory, count: int, random: RandomSource) -> Array[Item]:
	var candidates := all().filter(func(item: Item) -> bool: return not inventory.has(item.id))
	var picked: Array[Item] = []
	while picked.size() < count and not candidates.is_empty():
		picked.append(candidates.pop_at(random.pick_index(candidates.size())))
	return picked
