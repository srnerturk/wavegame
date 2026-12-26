class_name Elements
extends RefCounted
## Lays ice and fire on enemies without the blow that brings them. How a blow does it is tested in test_boon_blows.


## Returns whom the ice took hold of.
static func freeze(fight: ArenaSession, ids: Array[int]) -> Array[int]:
	return ids.filter(func(id: int) -> bool: return fight._freeze(fight._enemies[id], Frost.SECONDS))


## A fire that leaps once. Returns who caught it.
static func burn(fight: ArenaSession, ids: Array[int]) -> Array[int]:
	return ids.filter(func(id: int) -> bool: return fight._catch_fire(fight._enemies[id], true))
