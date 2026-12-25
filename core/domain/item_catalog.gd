class_name ItemCatalog
extends RefCounted
## Every item the game knows.

const MIRROR_SHARD := &"mirror_shard"
const FORKED_LIGHT := &"forked_light"
const ICE_CORE := &"ice_core"
const EMBER_SEED := &"ember_seed"
const LONG_HORIZON := &"long_horizon"
const WARD_SEAL := &"ward_seal"
const WIND_BOOTS := &"wind_boots"
const LIGHT_TRAIL := &"light_trail"
const CHAIN_SPARK := &"chain_spark"
const ECHO := &"echo"
const BLACK_HOLE := &"black_hole"
const BRITTLE_ICE := &"brittle_ice"
const GREEDY_LIGHT := &"greedy_light"
const LAST_BREATH := &"last_breath"
const TRAP_MASTER := &"trap_master"
const SHARP_LIGHT := &"sharp_light"
const RISING_LIGHT := &"rising_light"
const BLIND_SPOT := &"blind_spot"
const GLARE := &"glare"
const SCRIBE_QUILL := &"scribe_quill"
const CRACKED_CROWN := &"cracked_crown"
const GOLEM_HEART := &"golem_heart"
const WOLF_FANG := &"wolf_fang"
const TWIN_SHADOW := &"twin_shadow"
const KINGS_SEAL := &"kings_seal"


static func all() -> Array[Item]:
	return [
		Item.new(MIRROR_SHARD, 3000).with_shape(Mirror.new()),
		Item.new(FORKED_LIGHT, 5000).with_shape(Fork.new()),
		Item.new(ICE_CORE, 1500).with_chill(Chill.new()),
		Item.new(EMBER_SEED, 3000).with_blast(DeathBlast.new()),
		Item.new(LONG_HORIZON, 1500).with_shape(LongReach.new()),
		Item.new(WARD_SEAL, 5000).with_shield(),
		Item.new(WIND_BOOTS, 1500),
		Item.new(LIGHT_TRAIL, 3000),
		Item.new(CHAIN_SPARK, 5000),
		Item.new(ECHO, 5000),
		Item.new(BLACK_HOLE, 5000),
		Item.new(BRITTLE_ICE, 3000).that_needs(ICE_CORE),
		Item.new(GREEDY_LIGHT, 3000),
		Item.new(LAST_BREATH, 3000),
		Item.new(TRAP_MASTER, 1500),
		Item.new(SHARP_LIGHT, 3000),
		Item.new(RISING_LIGHT, 3000),
		Item.new(BLIND_SPOT, 5000),
		Item.new(GLARE, 3000),
		Item.new(SCRIBE_QUILL, 3000),
		Item.new(CRACKED_CROWN, 3000),
		Item.new(GOLEM_HEART, 3000),
		Item.new(WOLF_FANG, 3000),
		Item.new(TWIN_SHADOW, 5000),
		Item.new(KINGS_SEAL, 1500),
	]


static func find(id: StringName) -> Item:
	for item in all():
		if item.id == id:
			return item
	return null


## The items among these that would be of use to their buyer.
static func unowned(items: Array[Item], inventory: Inventory) -> Array[Item]:
	return items.filter(func(item: Item) -> bool:
		return not inventory.has(item.id) and inventory.can_use(item))


## Picks up to count different items that are not owned yet.
static func pick_unowned(
	items: Array[Item], inventory: Inventory, count: int, random: RandomSource
) -> Array[Item]:
	var candidates := unowned(items, inventory)
	var picked: Array[Item] = []
	while picked.size() < count and not candidates.is_empty():
		picked.append(candidates.pop_at(random.pick_index(candidates.size())))
	return picked
