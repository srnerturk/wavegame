extends GutTest

const Hazard := LayoutCatalog.HazardKind


func test_rooms_and_shops_come_in_the_designed_order() -> void:
	var shape := ""
	var letters := {RunRoute.Kind.ROOM: "R", RunRoute.Kind.SHOP: "S", RunRoute.Kind.BOSS: "B", RunRoute.Kind.SPELL: "P"}
	for step in RunRoute.new(ScriptedRandom.new()).steps:
		shape += letters[step.kind]
	assert_eq(shape, "RRPRSRRRRSRB")


func test_the_boss_waits_in_an_open_hall() -> void:
	assert_eq(RunRoute.new(ScriptedRandom.new()).steps.back().layout, &"open_hall")


func test_rooms_grow_harder() -> void:
	var budgets: Array[int] = []
	var waves: Array[int] = []
	for step in _rooms([0]):
		budgets.append(step.budget)
		waves.append(step.wave_count)
	assert_eq(budgets, [24, 28, 32, 36, 42, 48, 52, 58] as Array[int])
	assert_eq(waves, [2, 2, 3, 3, 3, 3, 3, 3] as Array[int])


func test_only_the_fifth_and_the_last_room_can_be_hard() -> void:
	for step in _rooms([0]):
		assert_eq(step.has_hard_version, step.number in [5, 8])


func test_a_layout_never_repeats_back_to_back(
	picks: Array = use_parameters([[0], [1], [0, 1, 1, 0], [7, 3, 5]])
) -> void:
	var rooms := _rooms(picks)
	for i in range(1, rooms.size()):
		assert_ne(rooms[i].layout, rooms[i - 1].layout)


func test_hazards_wait_for_the_room_that_introduces_them(
	picks: Array = use_parameters([[0], [1], [2, 5, 7], [9, 8, 7, 6]])
) -> void:
	var rooms := _rooms(picks)
	assert_eq(_hazard(rooms[0]), Hazard.NONE)
	assert_eq(_hazard(rooms[1]), Hazard.SPIKES)
	assert_ne(_hazard(rooms[2]), Hazard.FLAMES)
	assert_ne(_hazard(rooms[2]), Hazard.FIRE_BARS)
	assert_eq(_hazard(rooms[3]), Hazard.FLAMES)
	assert_ne(_hazard(rooms[4]), Hazard.FIRE_BARS)
	assert_ne(_hazard(rooms[5]), Hazard.FIRE_BARS)
	assert_eq(_hazard(rooms[6]), Hazard.FIRE_BARS)


func test_the_same_chance_gives_the_same_route() -> void:
	var one := _rooms([2, 0, 1])
	var other := _rooms([2, 0, 1])
	for i in one.size():
		assert_eq(one[i].layout, other[i].layout)


func _hazard(step: RunRoute.Step) -> LayoutCatalog.HazardKind:
	return LayoutCatalog.HAZARDS[step.layout]


func _rooms(picks: Array) -> Array[RunRoute.Step]:
	var script: Array[int] = []
	script.assign(picks)
	return RunRoute.new(ScriptedRandom.new(script)).steps.filter(
		func(step: RunRoute.Step) -> bool: return step.kind == RunRoute.Kind.ROOM
	)


func test_no_room_comes_twice_while_another_one_waits() -> void:
	for chapter_id: StringName in [ChapterCatalog.FADING_CATHEDRAL, ChapterCatalog.FROZEN_RAMPARTS]:
		for run_seed in 10:
			var seen := {}
			for step in RunRoute.new(EngineRandomSource.new(run_seed), ChapterCatalog.find(chapter_id)).steps:
				if step.kind == RunRoute.Kind.ROOM:
					assert_false(seen.has(step.layout), "%s in %s" % [step.layout, chapter_id])
					seen[step.layout] = true
