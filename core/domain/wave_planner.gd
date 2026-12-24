class_name WavePlanner
extends RefCounted
## Turns a room's budget into waves of enemies.

## Specials may take up to this share, so the crowd never disappears.
const SPECIAL_SHARE := 0.5
const NEWCOMERS := 2
## One in this many picks brings a swarm instead of a runner.
const SWARM_ODDS := 5
const FIRST_ROOM_WITH_ELITES := 6
## One in this many waves of a late room has an elite.
const ELITE_ODDS := 3


## Each wave is an array of enemy kind ids in the order they come out.
static func plan(
	budget: int, wave_count: int, room_number: int, random: RandomSource
) -> Array[Array]:
	var waves: Array[Array] = []
	var regular_budget := floorf(float(budget) / wave_count)
	var unspent := budget - regular_budget * wave_count
	for index in wave_count:
		var is_last := index == wave_count - 1
		var wave := Wave.new(random, room_number, index == 0, is_last)
		var leftover := wave.fill(regular_budget + (unspent if is_last else 0.0))
		unspent += leftover if not is_last else 0.0
		waves.append(wave.in_shuffled_order())
	return waves


class Wave:
	extends RefCounted

	var _random: RandomSource
	var _room_number: int
	var _is_first: bool
	var _is_last: bool
	## Groups come out together, so a swarm stays a swarm.
	var _groups: Array[Array] = []
	var _left := 0.0

	func _init(random: RandomSource, room_number: int, is_first: bool, is_last: bool) -> void:
		_random = random
		_room_number = room_number
		_is_first = is_first
		_is_last = is_last

	## Returns the part of the budget that could not be spent.
	func fill(budget: float) -> float:
		_left = budget
		var allowance := budget * WavePlanner.SPECIAL_SHARE
		_add_specials(allowance - _add_elite(allowance))
		_add_horde()
		return _left

	func in_shuffled_order() -> Array[StringName]:
		for i in range(_groups.size() - 1, 0, -1):
			var other := _random.pick_index(i + 1)
			var group := _groups[i]
			_groups[i] = _groups[other]
			_groups[other] = group
		var kinds: Array[StringName] = []
		for group in _groups:
			kinds.append_array(group)
		return kinds

	## Returns what it cost.
	func _add_elite(allowance: float) -> float:
		if _room_number < WavePlanner.FIRST_ROOM_WITH_ELITES:
			return 0.0
		if _random.pick_index(WavePlanner.ELITE_ODDS) != 0:
			return 0.0
		var elites := EnemyCatalog.elites().filter(
			func(kind: EnemyKind) -> bool: return kind.cost <= allowance)
		return _add(elites[_random.pick_index(elites.size())])

	func _add_specials(allowance: float) -> void:
		var candidates := EnemyCatalog.specials_known_in(_room_number)
		if _is_first:
			for kind in candidates.filter(_is_new):
				for i in WavePlanner.NEWCOMERS:
					allowance -= _add(kind)
			candidates = candidates.filter(func(kind: EnemyKind) -> bool: return not _is_new(kind))
		while true:
			candidates = candidates.filter(
				func(kind: EnemyKind) -> bool: return kind.cost <= allowance
			)
			if candidates.is_empty():
				return
			allowance -= _add(candidates[_random.pick_index(candidates.size())])

	func _add_horde() -> void:
		var runner := EnemyCatalog.find(EnemyCatalog.RUNNER)
		var swarmling := EnemyCatalog.find(EnemyCatalog.SWARMLING)
		var swarm_cost := swarmling.cost * swarmling.pack_size
		if _is_last and _left >= swarm_cost:
			_add(swarmling)
		while _left >= runner.cost:
			var wants_swarm := _random.pick_index(WavePlanner.SWARM_ODDS) == 0
			if _may_swarm() and wants_swarm and _left >= swarm_cost:
				_add(swarmling)
			else:
				_add(runner)

	## The very first room saves the swarm for its last wave.
	func _may_swarm() -> bool:
		return _room_number > 1 or _is_last

	func _is_new(kind: EnemyKind) -> bool:
		return kind.first_room == _room_number

	func _add(kind: EnemyKind) -> float:
		var group := []
		for i in kind.pack_size:
			group.append(kind.id)
		_groups.append(group)
		var cost := kind.cost * kind.pack_size
		_left -= cost
		return cost
