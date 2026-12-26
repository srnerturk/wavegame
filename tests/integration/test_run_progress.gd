extends GutTest
## A run inside the scene: what it opens is kept, and shown.

var store: FakeProgressStore
var run: Run


func before_each() -> void:
	store = FakeProgressStore.new()
	Run._sword = Run.SWORDS[0]


func after_each() -> void:
	Run._sword = null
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


func test_a_candle_lit_at_the_end_of_a_run_is_kept_at_once() -> void:
	_start(store)
	var saves := store.saves
	run._end_screen.candle_lit.emit()
	assert_eq(store.saves, saves + 1)


func test_only_unlocked_items_are_for_sale() -> void:
	_start(store)
	assert_eq(run._session._items.size(), 10)


## Tests, bots and trials must never touch what the player has achieved.
func test_the_players_own_progress_is_only_used_by_the_game_itself() -> void:
	_start(null)
	assert_true(run.progress_store is MemoryProgressStore)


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
	assert_almost_eq(run._spawner.pace, Difficulty.at(5).speed_factor, 0.001)
	assert_eq(run._session.hearts.maximum, 4)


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


## Bosses, chapters, levels and items are reached by playing, and in no other way.
func test_no_key_leads_past_the_game() -> void:
	var known: Array[String] = ["move_left", "move_right", "move_up", "move_down", "aim_left", "aim_right", "aim_up", "aim_down",
		"slash", "dash", "throw", "special", "pause"]
	var actions: Array[String] = []
	for action in InputMap.get_actions():
		if not action.begins_with("ui_"):
			actions.append(String(action))
	actions.sort()
	known.sort()
	assert_eq(actions, known)
