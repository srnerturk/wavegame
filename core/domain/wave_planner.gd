class_name WavePlanner
extends RefCounted
## Turns a room's budget into waves of enemies.

const NEWCOMERS := 2
## One in this many picks brings a pack instead of a single one.
const SWARM_ODDS := 5
## One in this many waves of a late room has an elite.
const ELITE_ODDS := 3


## Each wave is an array of enemy kind ids in the order they come out.
static func plan(
	budget: int, wave_count: int, room_number: int, random: RandomSource,
	chapter: Chapter = ChapterCatalog.first(), difficulty := Difficulty.at(1)
) -> Array[Array]:
	var waves: Array[Array] = []
	var regular_budget := floorf(float(budget) / wave_count)
	var unspent := budget - regular_budget * wave_count
	for index in wave_count:
		var is_last := index == wave_count - 1
		var wave := Wave.new(chapter, difficulty, random, room_number, index == 0, is_last)
		var leftover := wave.fill(regular_budget + (unspent if is_last else 0.0))
		unspent += leftover if not is_last else 0.0
		waves.append(wave.in_shuffled_order())
	return waves


class Wave:
	extends RefCounted

	var _chapter: Chapter
	var _difficulty: Difficulty
	var _random: RandomSource
	var _room_number: int
	var _is_first: bool
	var _is_last: bool
	## Groups come out together, so a swarm stays a swarm.
	var _groups: Array[Array] = []
	var _left := 0.0

	func _init(
		chapter: Chapter, difficulty: Difficulty, random: RandomSource, room_number: int,
		is_first: bool, is_last: bool
	) -> void:
		_chapter = chapter
		_difficulty = difficulty
		_random = random
		_room_number = room_number
		_is_first = is_first
		_is_last = is_last

	## Returns the part of the budget that could not be spent.
	func fill(budget: float) -> float:
		_left = budget
		var allowance := budget * _chapter.special_share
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
		if _room_number < _chapter.first_room_with_elites - _difficulty.rooms_with_elites_sooner:
			return 0.0
		if _random.pick_index(_difficulty.elite_odds) != 0:
			return 0.0
		var elites := _chapter.elites.map(EnemyCatalog.find).filter(
			func(kind: EnemyKind) -> bool: return (
				kind.cost <= allowance and _chapter.is_known_in(_room_number, kind.body)))
		return _add(elites[_random.pick_index(elites.size())])

	func _add_specials(allowance: float) -> void:
		var candidates := _chapter.specials_known_in(_room_number)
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
		var single := EnemyCatalog.find(_chapter.crowd)
		var pack := EnemyCatalog.find(_chapter.pack)
		var pack_cost := pack.cost * pack.pack_size
		if _is_last and _left >= pack_cost:
			_add(pack)
		while _left >= single.cost:
			var wants_pack := _random.pick_index(WavePlanner.SWARM_ODDS) == 0
			if _may_swarm() and wants_pack and _left >= pack_cost:
				_add(pack)
			else:
				_add(single)

	## The very first room saves the swarm for its last wave.
	func _may_swarm() -> bool:
		return _room_number > 1 or _is_last

	func _is_new(kind: EnemyKind) -> bool:
		return _chapter.first_room_of(kind.id) == _room_number

	func _add(kind: EnemyKind) -> float:
		var group := []
		for i in kind.pack_size:
			group.append(kind.id)
		_groups.append(group)
		var cost := kind.cost * kind.pack_size
		_left -= cost
		return cost
