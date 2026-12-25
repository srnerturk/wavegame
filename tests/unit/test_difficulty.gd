extends GutTest
## Every level is harder than the one before, but a blow can always be escaped.

const BOSS := 1


func _run(level: int, chapter := ChapterCatalog.FADING_CATHEDRAL) -> RunSession:
	return RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(),
		ChapterCatalog.find(chapter), Difficulty.at(level))


func _beaten(chapter: StringName, level: int) -> Progress:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.find(chapter), level)
	return progress


func test_the_first_level_is_the_game_as_it_was() -> void:
	var first := Difficulty.at(1)
	assert_eq(first.budget_factor, 1.0)
	assert_eq(first.speed_factor, 1.0)
	assert_eq(first.boss_health_factor, 1.0)
	assert_eq(first.heart_price_factor, 1.0)
	assert_eq(first.hearts, 5)
	assert_eq(_run(1).room_budget, ChapterCatalog.first().budgets[0])
	var untold := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	assert_eq(untold.difficulty.level, 1)


func test_every_level_is_harder_than_the_one_before(level: int = use_parameters([2, 3, 4, 5])) -> void:
	var easier := Difficulty.at(level - 1)
	var harder := Difficulty.at(level)
	assert_almost_eq(harder.budget_factor - easier.budget_factor, 0.15, 0.001)
	assert_almost_eq(harder.speed_factor - easier.speed_factor, 0.05, 0.001)
	assert_almost_eq(harder.boss_health_factor - easier.boss_health_factor, 0.1, 0.001)


func test_each_level_brings_a_rule_of_its_own() -> void:
	assert_eq(Difficulty.at(1).rooms_with_elites_sooner, 0)
	assert_eq(Difficulty.at(2).rooms_with_elites_sooner, 2)
	assert_eq(Difficulty.at(2).heart_price_factor, 1.0)
	assert_eq(Difficulty.at(3).heart_price_factor, 1.5)
	assert_eq(Difficulty.at(3).elite_odds, WavePlanner.ELITE_ODDS)
	assert_lt(Difficulty.at(4).elite_odds, WavePlanner.ELITE_ODDS)
	assert_eq(Difficulty.at(4).hearts, 5)
	assert_eq(Difficulty.at(5).hearts, 4)


func test_more_enemies_come() -> void:
	assert_eq(_run(3).room_budget, roundi(ChapterCatalog.first().budgets[0] * 1.3))


func test_the_run_begins_with_the_hearts_of_its_level() -> void:
	assert_eq(_run(5).hearts.maximum, 4)


func test_the_boss_endures_more_and_reaches_its_stages_at_the_same_share() -> void:
	var run := _run(5)
	run.skip_to_boss()
	run.tick(0.15)
	run.add_enemy(BOSS, EnemyCatalog.EMBER_GOLEM)
	run.tick(BossStages.CHANGE_SECONDS)
	run.bomber_struck([BOSS])
	assert_almost_eq(run.fight.boss.health_ratio, 1.0 - 10.0 / (900.0 * 1.4), 0.0001)


func test_ordinary_enemies_endure_no_more() -> void:
	var run := _run(5)
	run.add_enemy(7, EnemyCatalog.RUNNER)
	assert_eq(run.bomber_struck([7]).kill_count, 1)


func test_items_cost_more_because_more_enemies_pay_more() -> void:
	assert_almost_eq(_run(3).item_price_factor, 1.3, 0.001)
	assert_almost_eq(_run(3, ChapterCatalog.FROZEN_RAMPARTS).item_price_factor, 1.3 * 1.5, 0.001)


func test_a_dearer_heart_is_paid_in_full() -> void:
	var wallet := Wallet.new()
	wallet.earn(1499)
	var hearts := Hearts.new(5)
	hearts.take_hit()
	var shop := Shop.new(
		wallet, hearts, Inventory.new(), ScriptedRandom.new(), 1.0, ItemCatalog.all(), 1.5)
	assert_eq(shop.heart_price, 1500)
	assert_false(shop.can_buy_heart())
	wallet.earn(1)
	assert_true(shop.buy_heart())
	assert_eq(wallet.balance, 0)


func _elites_in(room: int, level: int, chapter: Chapter) -> Array[StringName]:
	var elites: Array[StringName] = []
	for run_seed in 60:
		for wave in WavePlanner.plan(
			roundi(chapter.budgets[room - 1] * Difficulty.at(level).budget_factor),
			3, room, EngineRandomSource.new(run_seed), chapter, Difficulty.at(level)):
			for id: StringName in wave:
				if EnemyCatalog.find(id).is_elite:
					elites.append(id)
	return elites


func test_elites_come_two_rooms_sooner_from_the_second_level_on() -> void:
	var chapter := ChapterCatalog.first()
	assert_eq(_elites_in(4, 1, chapter).size(), 0)
	assert_gt(_elites_in(4, 2, chapter).size(), 0)
	assert_eq(_elites_in(3, 2, chapter).size(), 0)


func test_nobody_meets_an_elite_of_a_kind_still_unknown() -> void:
	assert_does_not_have(
		_elites_in(4, 5, ChapterCatalog.first()), EnemyCatalog.ELITE_SHIELDBEARER, "they come in room 6")
	assert_does_not_have(
		_elites_in(1, 5, ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS)),
		EnemyCatalog.ELITE_RAMPART_ARCHER)


func test_elites_are_more_frequent_on_the_fourth_level() -> void:
	var chapter := ChapterCatalog.first()
	assert_gt(_elites_in(7, 4, chapter).size(), _elites_in(7, 3, chapter).size() * 1.2)


func test_a_beaten_level_opens_the_next_one_of_its_chapter_only() -> void:
	var progress := Progress.new()
	assert_eq(progress.open_level(ChapterCatalog.first()), 1)
	assert_true(progress.beat_level(ChapterCatalog.first(), 1))
	assert_eq(progress.open_level(ChapterCatalog.first()), 2)
	assert_eq(progress.open_level(ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS)), 1)
	assert_false(progress.beat_level(ChapterCatalog.first(), 1), "it was open already")
	assert_eq(progress.open_level(ChapterCatalog.first()), 2)


func test_nothing_comes_after_the_last_level() -> void:
	var progress := _beaten(ChapterCatalog.FADING_CATHEDRAL, 4)
	assert_false(progress.beat_level(ChapterCatalog.first(), Difficulty.HIGHEST))
	assert_eq(progress.open_level(ChapterCatalog.first()), Difficulty.HIGHEST)


## Whoever slew a boss before there were levels has beaten the first one.
func test_an_old_victory_counts() -> void:
	var progress := Progress.new()
	progress.advance(GoalCatalog.find(GoalCatalog.BOSS_SLAIN), 1)
	assert_eq(progress.open_level(ChapterCatalog.first()), 2)


func test_complete_progress_opens_every_level() -> void:
	for chapter in ChapterCatalog.all():
		assert_eq(Progress.complete().open_level(chapter), Difficulty.HIGHEST)


func test_a_victory_opens_the_next_level_and_is_kept() -> void:
	var store := FakeProgressStore.new()
	store.progress.beat_level(ChapterCatalog.first(), 1)
	var run := _run(2)
	var tracker := ProgressTracker.new(run, store.load_progress(), store)
	assert_eq(tracker.opened_level, 0)
	run.skip_to_boss()
	run.tick(0.15)
	run.add_enemy(BOSS, EnemyCatalog.EMBER_GOLEM)
	while run.state == RunSession.State.FIGHTING:
		run.tick(BossStages.CHANGE_SECONDS)
		run.bomber_struck([BOSS])
	assert_eq(tracker.opened_level, 3)
	assert_eq(store.progress.open_level(ChapterCatalog.first()), 3)


func test_a_diary_knows_the_level() -> void:
	var diary := FakeRunDiary.new()
	var run := _run(4)
	var chronicler := RunChronicler.new(run, &"dawn", diary)
	while run.state == RunSession.State.FIGHTING:
		run.player_was_hit()
	assert_not_null(chronicler)
	assert_eq(diary.records[0].level, 4)
