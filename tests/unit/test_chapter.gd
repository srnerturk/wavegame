extends GutTest
## Each chapter has its own rooms, enemies, budgets and boss. The rules of a run stay the same.

const Hazard := LayoutCatalog.HazardKind

var cathedral := ChapterCatalog.find(ChapterCatalog.FADING_CATHEDRAL)
var ramparts := ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS)


func _plan(chapter: Chapter, room: int, run_seed: int) -> Array:
	var kinds := []
	for wave in WavePlanner.plan(
		chapter.budgets[room - 1], chapter.waves_in(room), room, EngineRandomSource.new(run_seed), chapter):
		kinds.append_array(wave)
	return kinds


func _run(chapter: Chapter) -> RunSession:
	return RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(), chapter)


func test_a_run_plays_the_first_chapter_unless_told_otherwise() -> void:
	var run := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	assert_eq(run.chapter, cathedral)
	assert_eq(run.layout in cathedral.layouts, true)


func test_every_room_of_the_second_chapter_is_harder_than_the_same_room_before() -> void:
	assert_eq(ramparts.budgets.size(), cathedral.budgets.size())
	for i in ramparts.budgets.size():
		assert_gte(ramparts.budgets[i], cathedral.budgets[i] * 1.3)
		assert_gte(ramparts.waves_in(i + 1), cathedral.waves_in(i + 1))


func test_the_second_chapter_sends_fewer_harmless_enemies() -> void:
	var share := func(chapter: Chapter) -> float:
		var special := 0.0
		var all := 0.0
		for run_seed in 20:
			for id: StringName in _plan(chapter, 6, run_seed):
				var kind := EnemyCatalog.find(id)
				all += kind.cost
				special += 0.0 if kind.is_horde else kind.cost
		return special / all
	assert_gt(share.call(ramparts), share.call(cathedral) + 0.05)


func test_elites_come_sooner_in_the_second_chapter() -> void:
	var count := func(chapter: Chapter) -> int:
		var elites := 0
		for run_seed in 40:
			elites += _plan(chapter, 3, run_seed).filter(
				func(id: StringName) -> bool: return EnemyCatalog.find(id).is_elite).size()
		return elites
	assert_eq(count.call(cathedral), 0)
	assert_gt(count.call(ramparts), 0)


func test_only_the_chapters_own_enemies_come() -> void:
	for run_seed in 10:
		for room in range(1, 9):
			for id: StringName in _plan(ramparts, room, run_seed):
				var body := EnemyCatalog.find(id).body
				assert_true(EnemyCatalog.find(body).is_horde or ramparts.first_room_of(body) <= room, id)
				assert_ne(body, EnemyCatalog.EMBERLING, "fire does not live in the frost")


## More enemies pay more. Dearer items keep buying a choice.
func test_shops_are_dearer_where_enemies_pay_more() -> void:
	assert_eq(cathedral.price_factor, 1.0)
	assert_between(
		ramparts.price_factor, 1.1, float(ramparts.budgets[0]) / cathedral.budgets[0])
	var prices := {}
	for chapter: Chapter in [cathedral, ramparts]:
		var run := _run(chapter)
		run._open_shop(run._route.steps.filter(
			func(step: RunRoute.Step) -> bool: return step.kind == RunRoute.Kind.SHOP)[0])
		prices[chapter] = float(run.shop.offers[0].price) / run.shop.offers[0].item.price
	assert_almost_eq(prices[ramparts] / prices[cathedral], ramparts.price_factor, 0.01)


func test_the_route_only_leads_through_the_chapters_rooms() -> void:
	for chapter: Chapter in [cathedral, ramparts]:
		for step in RunRoute.new(EngineRandomSource.new(5), chapter).steps:
			if step.kind == RunRoute.Kind.ROOM:
				assert_true(step.layout in chapter.layouts, step.layout)
				assert_eq(step.budget, chapter.budgets[step.number - 1])


func test_a_run_ends_with_the_chapters_boss() -> void:
	for chapter: Chapter in [cathedral, ramparts]:
		var run := _run(chapter)
		run.skip_to_boss()
		assert_eq(run.tick(1.0), [chapter.boss] as Array[StringName])
		assert_eq(run.layout, chapter.boss_layout)


func test_the_army_of_the_ramparts_replaces_the_crowd_of_the_cathedral() -> void:
	var seen := {}
	for run_seed in 20:
		for room in range(1, 9):
			for id: StringName in _plan(ramparts, room, run_seed):
				seen[EnemyCatalog.find(id).body] = true
	assert_true(seen.has(EnemyCatalog.FROZEN_SOLDIER))
	assert_true(seen.has(EnemyCatalog.SNOW_WOLF))
	assert_false(seen.has(EnemyCatalog.RUNNER))
	assert_false(seen.has(EnemyCatalog.SWARMLING))


func test_the_boss_calls_the_crowd_of_its_chapter() -> void:
	var run := _run(ramparts)
	run.skip_to_boss()
	assert_eq(run.call_guards()[0], EnemyCatalog.FROZEN_SOLDIER)


func test_the_ramparts_have_their_own_archers_and_a_bell_ringer() -> void:
	var seen := {}
	for run_seed in 20:
		for room in range(1, 9):
			for id: StringName in _plan(ramparts, room, run_seed):
				seen[EnemyCatalog.find(id).body] = true
	assert_true(seen.has(EnemyCatalog.RAMPART_ARCHER))
	assert_true(seen.has(EnemyCatalog.BELL_RINGER))
	assert_false(seen.has(EnemyCatalog.ARCHER))
	assert_true(EnemyCatalog.find(EnemyCatalog.ELITE_RAMPART_ARCHER).holds_high_ground)


func test_the_ramparts_introduce_their_traps_one_by_one() -> void:
	assert_eq(ramparts.layouts.size(), 8)
	for run_seed in 10:
		var hazards := []
		for step in RunRoute.new(EngineRandomSource.new(run_seed), ramparts).steps:
			if step.kind == RunRoute.Kind.ROOM:
				hazards.append(LayoutCatalog.HAZARDS[step.layout])
		assert_eq(hazards[0], Hazard.NONE)
		assert_eq(hazards[1], Hazard.SPIKES)
		assert_eq(hazards[2], Hazard.ICE)
		assert_ne(hazards[3], Hazard.ICICLES)
		assert_eq(hazards[4], Hazard.ICICLES)


func test_a_mimic_waits_behind_the_hard_door_of_the_library() -> void:
	var library := ChapterCatalog.find(ChapterCatalog.SUNKEN_LIBRARY)
	assert_eq(library.lurker, EnemyCatalog.MIMIC)
	for is_hard: bool in [false, true]:
		var run := RunSession.new(
			TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(), library)
		run._is_room_hard = is_hard
		run._advance()
		assert_eq(run.tick(1.0).has(EnemyCatalog.MIMIC), is_hard)


func test_the_library_is_part_of_the_game() -> void:
	var library := ChapterCatalog.find(ChapterCatalog.SUNKEN_LIBRARY)
	assert_has(ChapterCatalog.all(), library)
	assert_eq(library.opened_by, GoalCatalog.COMMANDER_SLAIN)
	assert_eq(library.boss, EnemyCatalog.SHADOW_SAGE)
	assert_gte(library.elites.size(), 3)


func test_the_story_ends_in_the_palace() -> void:
	var palace := ChapterCatalog.find(ChapterCatalog.BROKEN_PALACE)
	assert_eq(ChapterCatalog.all().size(), Story.SUN_PIECES)
	assert_eq(palace.boss, EnemyCatalog.CROWNED_KING)
	for chapter in ChapterCatalog.all():
		assert_eq(ChapterCatalog.is_last(chapter), chapter == palace, chapter.id)


func test_the_dim_rooms_of_the_library_come_last() -> void:
	var library := ChapterCatalog.find(ChapterCatalog.SUNKEN_LIBRARY)
	for room in range(1, 7):
		assert_false(library.layouts_suited_for(room).has(&"black_water"))
		assert_false(library.layouts_suited_for(room).has(&"dark_archive"))
	for pick in 5:
		var layouts := RunRoute.new(ScriptedRandom.new([pick, 0, 1, pick, 0, 1, pick, 0]), library).steps.filter(
			func(step: RunRoute.Step) -> bool: return step.kind == RunRoute.Kind.ROOM
		).map(func(step: RunRoute.Step) -> StringName: return step.layout)
		assert_true(layouts.slice(6).has(&"black_water") and layouts.slice(6).has(&"dark_archive"))
