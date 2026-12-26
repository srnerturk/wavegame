extends GutTest
## What happens in a run counts towards the goals.

var store: FakeProgressStore
var run: RunSession
var tracker: ProgressTracker
var _next_id := 0


func before_each() -> void:
	store = FakeProgressStore.new()
	_begin()


func _begin() -> void:
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	tracker = ProgressTracker.new(run, store.load_progress(), store)
	watch_signals(tracker)


func _add_runners(count: int) -> Array[ArenaSession.Target]:
	var targets: Array[ArenaSession.Target] = []
	for i in count:
		_next_id += 1
		run.add_enemy(_next_id, EnemyCatalog.RUNNER)
		targets.append(ArenaSession.Target.new(_next_id, Vector2(1, 0), 0.4))
	return targets


func _slay(count: int) -> void:
	run.strike(Swing.single(_beam(), Vector2.ZERO, Vector2.RIGHT), _add_runners(count))


func _slay_with_one_special(count: int) -> void:
	run.strike(Swing.special(_beam(), Vector2.ZERO, Vector2.RIGHT), _add_runners(count))


func _beam() -> Beam:
	return ArcBeam.new(4.0, 120.0, 1000, false)


func _tally(id: StringName) -> int:
	return store.progress.tally_of(GoalCatalog.find(id))


func test_counts_the_slain_over_all_runs() -> void:
	_slay(3)
	_begin()
	_slay(2)
	assert_eq(_tally(GoalCatalog.SLAYER), 5)


func test_an_enemy_that_destroys_itself_does_not_count() -> void:
	run.enemy_expired(_add_runners(1)[0].id)
	assert_eq(_tally(GoalCatalog.SLAYER), 0)


func test_knows_the_highest_combo_and_score() -> void:
	_slay(12)
	assert_eq(_tally(GoalCatalog.COMBO), run.fight.multiplier)
	assert_eq(_tally(GoalCatalog.HIGH_SCORE), run.total_score)


func test_counts_what_one_special_slays() -> void:
	_slay_with_one_special(7)
	_slay_with_one_special(4)
	_slay(12)
	assert_eq(_tally(GoalCatalog.SPECIAL_KILLS), 7)


func test_ice_counts_within_one_run_and_only_with_the_ice_core() -> void:
	_slay(3)
	assert_eq(_tally(GoalCatalog.ICE_KILLS), 0)
	run.inventory.add(ItemCatalog.find(ItemCatalog.ICE_CORE))
	_slay(3)
	_slay(4)
	assert_eq(_tally(GoalCatalog.ICE_KILLS), 7)
	_begin()
	run.inventory.add(ItemCatalog.find(ItemCatalog.ICE_CORE))
	_slay(2)
	assert_eq(_tally(GoalCatalog.ICE_KILLS), 7)


func test_only_traps_count_for_the_trap_goal() -> void:
	run.inventory.add(ItemCatalog.find(ItemCatalog.TRAP_MASTER))
	var ids: Array[int] = [_add_runners(1)[0].id]
	run.hazard_struck(ids)
	_slay(1)
	assert_eq(_tally(GoalCatalog.TRAPPER), 1)
	ids = [_add_runners(1)[0].id]
	run.bomber_struck(ids)
	assert_eq(_tally(GoalCatalog.TRAPPER), 1)


func test_a_room_survived_on_the_last_heart_counts() -> void:
	_clear_room()
	assert_eq(_tally(GoalCatalog.LAST_HEART), 0)
	run.enter_door()
	for i in 4:
		run.player_was_hit()
	_clear_room()
	assert_eq(_tally(GoalCatalog.LAST_HEART), 1)


func _clear_room() -> void:
	while run.state == RunSession.State.FIGHTING:
		for kind in run.tick(0.15):
			_slay(1)


func test_meeting_and_slaying_the_boss_count() -> void:
	run.skip_to_boss()
	assert_signal_emitted(tracker, "goal_reached")
	assert_eq(_tally(GoalCatalog.BOSS_MET), 1)
	assert_eq(_tally(GoalCatalog.BOSS_SLAIN), 0)
	run.tick(0.15)
	run.add_enemy(999, EnemyCatalog.EMBER_GOLEM)
	run.fight.boss.stages = null
	run.fight.boss.health = 1
	run.hazard_struck([999])
	assert_eq(_tally(GoalCatalog.BOSS_SLAIN), 1)


func test_a_reached_goal_is_announced_and_saved_at_once() -> void:
	store.progress.advance(GoalCatalog.find(GoalCatalog.SLAYER), 999)
	assert_eq(store.saves, 0)
	_slay(1)
	assert_eq(store.saves, 1)
	assert_signal_emit_count(tracker, "goal_reached", 1)
	assert_eq(tracker.reached, [GoalCatalog.find(GoalCatalog.SLAYER)] as Array[Goal])
	_slay(1)
	assert_signal_emit_count(tracker, "goal_reached", 1)


func test_the_end_of_a_room_saves() -> void:
	_clear_room()
	assert_eq(store.saves, 1)


func test_death_saves_and_settles_the_best_score() -> void:
	_slay(2)
	for i in Difficulty.USUAL_HEARTS:
		run.player_was_hit()
	assert_eq(store.progress.best_score, run.total_score)
	assert_true(tracker.is_best_score)
	assert_eq(store.saves, 1)


func test_a_run_that_beats_nothing_is_not_the_best() -> void:
	store.progress.offer_score(1_000_000)
	for i in Difficulty.USUAL_HEARTS:
		run.player_was_hit()
	assert_false(tracker.is_best_score)


func _enter_ramparts() -> void:
	run = RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(),
		ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS))
	tracker = ProgressTracker.new(run, store.load_progress(), store)
	watch_signals(tracker)
	tracker.run_began()


func test_setting_foot_on_the_ramparts_opens_the_daggers() -> void:
	tracker.run_began()
	assert_false(store.progress.is_unlocked(&"daggers"))
	_enter_ramparts()
	assert_true(store.progress.is_unlocked(&"daggers"))
	assert_signal_emitted(tracker, "goal_reached")
	assert_eq(store.saves, 1)


func test_each_boss_counts_for_itself() -> void:
	_enter_ramparts()
	run.skip_to_boss()
	run.tick(0.15)
	run.add_enemy(999, EnemyCatalog.DAWNLESS_COMMANDER)
	run.fight.boss.stages = null
	run.fight.boss.may_rise = false
	run.fight.boss.health = 1
	run.hazard_struck([999])
	assert_true(store.progress.is_unlocked(&"whip"))
	assert_eq(_tally(GoalCatalog.BOSS_SLAIN), 0)
	assert_eq(_tally(GoalCatalog.BOSS_MET), 0)


func test_critical_blows_count_over_all_runs_and_in_one() -> void:
	for i in 3:
		run.critical_landed.emit()
	assert_eq(_tally(GoalCatalog.CRITICALS), 3)
	assert_eq(_tally(GoalCatalog.BRIGHT_RUN), 3)
	_begin()
	run.critical_landed.emit()
	assert_eq(_tally(GoalCatalog.CRITICALS), 4)
	assert_eq(_tally(GoalCatalog.BRIGHT_RUN), 3)


func test_critical_goals_open_their_items() -> void:
	assert_eq(GoalCatalog.opening(ItemCatalog.BLIND_SPOT).target, 50)
	assert_eq(GoalCatalog.opening(ItemCatalog.GLARE).target, 15)
	assert_null(GoalCatalog.opening(ItemCatalog.SHARP_LIGHT))
	assert_null(GoalCatalog.opening(ItemCatalog.RISING_LIGHT))


func test_the_first_victory_of_a_chapter_is_told_apart_from_the_others() -> void:
	run._did_win = true
	run.ended.emit()
	assert_true(tracker.is_first_victory)
	_begin()
	assert_false(tracker.is_first_victory, "nothing is won yet")
	run._did_win = true
	run.ended.emit()
	assert_false(tracker.is_first_victory)
