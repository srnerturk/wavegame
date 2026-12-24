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
	assert_eq(run._session._items.size(), 8)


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
