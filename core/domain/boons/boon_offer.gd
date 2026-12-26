class_name BoonOffer
extends RefCounted
## Which boons the candle maker shows at once.

const OPTION_COUNT := 3
## A rare one comes only once in this many offers, unless a place would stay empty.
const RARE_ONCE_IN := 2


## Each for another move that carries nothing yet. Once too few moves are left, one comes with two elements.
static func pick(open: Array[Boon], owned: BoonSet, random: RandomSource) -> Array[Boon]:
	var free := open.filter(func(boon: Boon) -> bool:
		return not boon.is_rare and owned.on(boon.move) == null)
	var options: Array[Boon] = []
	while options.size() < OPTION_COUNT and not free.is_empty():
		var fresh := free.filter(func(boon: Boon) -> bool: return not _has_move(options, boon.move))
		var pool := free if fresh.is_empty() else fresh
		var boon: Boon = pool[random.pick_index(pool.size())]
		options.append(boon)
		free.erase(boon)
	var rare := open.filter(func(boon: Boon) -> bool: return boon.is_rare and not owned.has(boon.id))
	if rare.is_empty():
		return options
	var has_room := options.size() < OPTION_COUNT
	if has_room or random.pick_index(RARE_ONCE_IN) == 0:
		if not has_room:
			options.pop_back()
		options.append(rare[random.pick_index(rare.size())])
	return options


static func _has_move(boons: Array[Boon], move: Boon.Move) -> bool:
	return boons.any(func(boon: Boon) -> bool: return boon.move == move)
