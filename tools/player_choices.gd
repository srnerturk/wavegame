extends RefCounted
## What a kind of player buys, takes and plays next. It knows nothing of rooms and enemies.

const Profile := preload("res://tools/player_profile.gd")

## How good an item sounds to somebody who reads its card, from 0 to 10. What is missing here counts as USUAL.
const WORTH: Dictionary[StringName, float] = {
	&"forked_light": 9.0, &"echo": 8.0, &"chain_spark": 8.0, &"ward_seal": 8.0, &"golem_heart": 8.0,
	&"ember_seed": 7.0, &"brittle_ice": 7.0, &"mirror_shard": 6.0, &"ice_core": 6.0, &"sharp_light": 6.0,
	&"rising_light": 6.0, &"black_hole": 4.0, &"light_trail": 4.0, &"greedy_light": 3.0, &"last_breath": 3.0,
	&"trap_master": 3.0,
}
const USUAL := 5.0
const FRIENDS_BONUS := 2.0
## Things that make each other better.
const FRIENDS: Array[Array] = [
	[&"ice_core", &"brittle_ice"], [&"sharp_light", &"rising_light", &"blind_spot", &"glare"],
	[&"forked_light", &"mirror_shard", &"echo"], [&"ember_seed", &"chain_spark"],
	[&"wind_boots", &"light_trail", &"wolf_fang"], [&"black_hole", &"cracked_crown"],
	[&"scribe_quill", &"twin_shadow"],
]
## Below this it keeps its gold for the next shop.
const LEAST_WORTH := 4.0
## What an expert saves its wax for, one step after the other. Others light the best one they can pay now.
const CANDLES: Array[StringName] = [
	&"candle_heart", &"candle_blade", &"candle_blade", &"candle_breath", &"candle_heart", &"candle_blade",
	&"candle_sun", &"candle_wind", &"candle_blade", &"candle_sun", &"candle_wind", &"candle_wind",
	&"candle_purse", &"candle_purse", &"candle_purse"]
const DEFEATS_UNTIL_ANOTHER_SWORD := 3
const DEFEATS_UNTIL_ELSEWHERE := 6

var profile: Profile
var _chance := RandomNumberGenerator.new()


func _init(p_profile: Profile, p_seed: int) -> void:
	profile = p_profile
	_chance.seed = p_seed


func worth_of(id: StringName, owned: Array[StringName]) -> float:
	if profile.taste == Profile.Taste.ANYTHING:
		return _chance.randf_range(LEAST_WORTH, 10.0)
	var worth: float = WORTH.get(id, USUAL)
	if profile.taste == Profile.Taste.STRONG:
		return worth + _chance.randf_range(-2.0, 2.0)
	for circle in FRIENDS:
		if id in circle:
			worth += FRIENDS_BONUS * circle.filter(func(friend: StringName) -> bool: return friend in owned).size()
	return worth


## The best of these, or -1 when none is worth it. A null stands for gold.
func best_item(items: Array, owned: Array[StringName], least := 0.0) -> int:
	var best := -1
	var most := least
	for i in items.size():
		var worth := worth_of(items[i].id, owned) if items[i] else 1.0
		if worth >= most:
			most = worth
			best = i
	return best


## Whether a heart comes before any item.
func wants_heart_first(hearts: int) -> bool:
	return hearts < profile.careful_below


func takes_hard_door(hearts: int) -> bool:
	return hearts >= profile.careful_below and _chance.randf() < profile.hard_door_share


func opens_chest(hearts: int) -> bool:
	return hearts > profile.careful_below and _chance.randf() < profile.chest_share


## Only when nothing on offer is worth buying, and enough gold is left for what comes.
func rerolls(price: int, gold: int) -> bool:
	return profile.taste == Profile.Taste.FITTING and gold >= price * 5


## Boons are only read by name: they come from another part of the game.
func best_boon(boons: Array, owned: Array) -> int:
	if profile.taste == Profile.Taste.ANYTHING:
		return _chance.randi_range(0, boons.size() - 1)
	var best := 0
	var most := -1.0
	for i in boons.size():
		var worth := _chance.randf_range(0.0, 1.0) + (1.5 if boons[i].is_rare else 0.0)
		if profile.taste == Profile.Taste.FITTING:
			for other in owned:
				worth += 2.0 if other.element == boons[i].element and not other.is_rare else 0.0
		if worth > most:
			most = worth
			best = i
	return best


## The candle to light now, or nothing. Takes the price of the next step of each, and how many steps burn already.
func next_candle(prices: Dictionary[StringName, int], steps: Dictionary[StringName, int], wax: int) -> StringName:
	var open := prices.keys().filter(func(id: StringName) -> bool: return prices[id] > 0)
	var payable := open.filter(func(id: StringName) -> bool: return prices[id] <= wax)
	if payable.is_empty():
		return &""
	if profile.taste == Profile.Taste.ANYTHING:
		return payable[_chance.randi_range(0, payable.size() - 1)]
	var left := steps.duplicate()
	for id in CANDLES:
		if left.get(id, 0) > 0:
			left[id] -= 1
		elif id in payable:
			return id
		elif id in open and profile.taste == Profile.Taste.FITTING:
			return &""
	return payable[0]


## A new weapon is tried at once. After some defeats another one gets its chance.
func next_sword(open: Array[StringName], tried: Array[StringName], current: StringName, defeats: int) -> StringName:
	for sword in open:
		if sword not in tried:
			return sword
	if defeats > 0 and defeats % DEFEATS_UNTIL_ANOTHER_SWORD == 0 or _chance.randf() < 0.15:
		var others := open.filter(func(sword: StringName) -> bool: return sword != current)
		if not others.is_empty():
			return others[_chance.randi_range(0, others.size() - 1)]
	return current


## Places are [chapter, level], those that are open and not beaten yet. The easiest one comes first, so a new
## chapter before a higher level. Who loses again and again goes somewhere else for a while.
func next_place(places: Array, defeats: Dictionary) -> Array:
	var sorted := places.duplicate()
	sorted.sort_custom(func(a: Array, b: Array) -> bool:
		var tired_a: int = defeats.get(a, 0) / DEFEATS_UNTIL_ELSEWHERE
		var tired_b: int = defeats.get(b, 0) / DEFEATS_UNTIL_ELSEWHERE
		return [tired_a, a[1], a[0]] < [tired_b, b[1], b[0]])
	return [] if sorted.is_empty() else sorted[0]
