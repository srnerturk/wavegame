extends GutTest

const HORDE: Array[StringName] = [EnemyCatalog.RUNNER, EnemyCatalog.SWARMLING]


func _plan(room: int, picks: Array[int] = [3, 1, 4, 1, 5, 9, 2, 6]) -> Array[Array]:
	var waves := 2 if room <= 2 else 3
	return WavePlanner.plan(ChapterCatalog.first().budgets[room - 1], waves, room, ScriptedRandom.new(picks))


func _is_plain_special(id: StringName) -> bool:
	var kind := EnemyCatalog.find(id)
	return not kind.is_horde and not kind.is_elite


func _cost(kinds: Array) -> float:
	return kinds.reduce(func(sum: float, id: StringName) -> float:
		return sum + EnemyCatalog.find(id).cost, 0.0)


func test_spends_the_whole_budget_but_never_more(
	room: int = use_parameters([1, 2, 3, 4, 5, 6, 7, 8])
) -> void:
	var total := 0.0
	for wave in _plan(room):
		total += _cost(wave)
	assert_between(total, ChapterCatalog.first().budgets[room - 1] - 1.0, float(ChapterCatalog.first().budgets[room - 1]))


func test_at_least_half_of_the_budget_is_horde(
	room: int = use_parameters([3, 4, 5, 6, 7, 8])
) -> void:
	var horde := 0.0
	for wave in _plan(room):
		horde += _cost(wave.filter(func(id: StringName) -> bool: return id in HORDE))
	assert_gte(horde, ChapterCatalog.first().budgets[room - 1] / 2.0 - 1.0)


func test_nobody_comes_before_their_first_room(
	room: int = use_parameters([1, 2, 3, 4, 5, 6, 7, 8])
) -> void:
	for wave in _plan(room):
		for id: StringName in wave.filter(_is_plain_special):
			assert_lte(ChapterCatalog.first().first_room_of(id), room)


func test_a_new_enemy_is_introduced_by_exactly_two(
	params: Array = use_parameters([
		[3, EnemyCatalog.ARCHER], [5, EnemyCatalog.BOMBER],
		[4, EnemyCatalog.FROSTLING], [6, EnemyCatalog.SHIELDBEARER], [7, EnemyCatalog.EMBERLING],
		[8, EnemyCatalog.EMBER_MAGE],
	])
) -> void:
	assert_eq(_plan(params[0])[0].count(params[1]), 2)


func test_swarmlings_come_in_packs() -> void:
	for wave in _plan(4):
		assert_eq(wave.count(EnemyCatalog.SWARMLING) % 5, 0)


func test_the_first_room_shows_the_swarm_only_at_the_end() -> void:
	var waves := _plan(1)
	assert_eq(waves[0].count(EnemyCatalog.SWARMLING), 0)
	assert_gt(waves[1].count(EnemyCatalog.SWARMLING), 0)


func test_the_same_chance_gives_the_same_waves() -> void:
	assert_eq(_plan(7), _plan(7))
