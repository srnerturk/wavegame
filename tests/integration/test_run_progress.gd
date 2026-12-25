extends GutTest
## A run inside the scene: what it opens is kept, and shown.

var store: FakeProgressStore
var run: Run


func before_each() -> void:
	store = FakeProgressStore.new()
	Run._sword = Run.SWORDS[0]


func after_each() -> void:
	Run._sword = null
	Run._is_boss_trial = false
	Run._is_everything_open = false
	Run._is_level_trial = false
	Run._level = 1
	Engine.time_scale = 1.0


func _start(p_store: ProgressStore) -> void:
	run = load("res://game/run/run.tscn").instantiate()
	run.progress_store = p_store
	add_child_autofree(run)


func test_a_goal_reached_in_the_run_is_kept_and_shown() -> void:
	store.progress.advance(GoalCatalog.find(GoalCatalog.SLAYER), 999)
	_start(store)
	run._session.add_enemy(1, EnemyCatalog.RUNNER)
	run._session.bomber_struck([1])
	assert_gt(store.saves, 0)
	assert_eq(run._hud.get_node("Unlocks").get_child_count(), 1)


func test_only_unlocked_items_are_for_sale() -> void:
	_start(store)
	assert_eq(run._session._items.size(), 10)


## Tests, bots and trials must never touch what the player has achieved.
func test_the_players_own_progress_is_only_used_by_the_game_itself() -> void:
	_start(null)
	assert_true(run.progress_store is MemoryProgressStore)


func test_trials_are_not_kept(is_boss_trial: bool = use_parameters([true, false])) -> void:
	Run._is_boss_trial = is_boss_trial
	Run._is_everything_open = not is_boss_trial
	_start(store)
	assert_true(run.progress_store is MemoryProgressStore)
	assert_eq(run._session._items.size(), ItemCatalog.all().size())
	assert_eq(store.saves, 0)


func test_a_run_left_behind_is_written_down() -> void:
	var diary := FakeRunDiary.new()
	run = load("res://game/run/run.tscn").instantiate()
	run.progress_store = store
	run.run_diary = diary
	add_child(run)
	run._hurt_player(EnemyCatalog.ARCHER)
	run._session.room_survived.emit()
	run.free()
	assert_eq(diary.records.size(), 1)
	assert_eq(diary.records[0].sword, Run.SWORDS[0].id)
	assert_eq(diary.records[0].rooms[0].hearts_lost, {EnemyCatalog.ARCHER: 1} as Dictionary[StringName, int])


func test_what_tests_and_trials_do_is_not_written_down() -> void:
	_start(null)
	assert_true(run.run_diary is MemoryRunDiary)


func test_a_run_plays_the_chosen_level() -> void:
	Run._level = 5
	_start(store)
	Run._level = 1
	assert_eq(run._session.difficulty.level, 5)
	assert_almost_eq(run._spawner.pace, 1.2, 0.001)
	assert_eq(run._session.hearts.maximum, 4)


func test_a_level_tried_out_opens_nothing() -> void:
	Run._is_level_trial = true
	Run._level = 4
	_start(store)
	assert_true(run.progress_store is MemoryProgressStore)
	assert_eq(run._session.difficulty.level, 4)


func test_trying_out_levels_goes_round() -> void:
	assert_eq(Run.level_after(1), 2)
	assert_eq(Run.level_after(Difficulty.HIGHEST), 1)


func test_a_harder_level_is_announced(level: int = use_parameters([1, 3])) -> void:
	Run._level = level
	_start(store)
	var notice := run._hud._notice as Label
	assert_eq(notice.text == tr("LEVEL_NUMBER") % level, level > 1)


func test_the_pause_knows_the_run() -> void:
	Run._level = 2
	_start(store)
	assert_string_contains(
		(run._pause_screen.get_node("%Place") as Label).text, tr("LEVEL_NUMBER") % 2)
