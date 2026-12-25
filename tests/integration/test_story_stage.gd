extends GutTest
## The scenes of the story inside a real run: when they are told, how they end, what they leave behind.

var store: FakeProgressStore
var run: Run
var story: StoryStage
var board: Soundboard


func before_each() -> void:
	store = FakeProgressStore.new()


func after_each() -> void:
	Run._sword = null
	Run._is_changing_sword = false
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _start(sword: SwordResource = null) -> void:
	Run._sword = sword
	run = load("res://game/run/run.tscn").instantiate()
	run.progress_store = store
	add_child_autofree(run)
	story = run.get_node("StoryStage")
	board = run.get_node("Sounds/Board")
	watch_signals(board)


func _meet_boss(chapter := ChapterCatalog.FADING_CATHEDRAL) -> void:
	Run._chapter = chapter
	_start(Run.SWORDS[0])
	run._session.skip_to_boss()
	run._show_next_step()


func _press_key() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_G
	event.pressed = true
	Input.parse_input_event(event)
	await wait_process_frames(2)


func _skip() -> void:
	await wait_seconds(SkipPrompt.GRACE_SECONDS + 0.1)
	await _press_key()


func _assert_heard(expected: Array[StringName]) -> void:
	var heard := range(get_signal_emit_count(board, "played")).map(
		func(index: int) -> StringName: return get_signal_parameters(board, "played", index)[0])
	for sound in expected:
		assert_has(heard, sound)


func _is_choosing_sword() -> bool:
	return (run.get_node("SwordSelectScreen") as CanvasLayer).visible


func test_the_opening_comes_before_the_first_sword() -> void:
	_start()
	assert_true(story.is_telling)
	assert_false(_is_choosing_sword())
	await _skip()
	assert_false(story.is_telling)
	assert_true(_is_choosing_sword())


func test_every_run_from_the_menu_begins_with_the_opening(
	chapter: StringName = use_parameters([ChapterCatalog.FADING_CATHEDRAL, ChapterCatalog.FROZEN_RAMPARTS])
) -> void:
	Run._chapter = chapter
	for time in 2:
		_start()
		assert_true(story.is_telling)
		run.queue_free()
		await wait_process_frames(2)


func test_another_sword_or_another_try_does_not_tell_it_again() -> void:
	Run._is_changing_sword = true
	_start()
	assert_false(story.is_telling)
	assert_true(_is_choosing_sword())
	_start(Run.SWORDS[0])
	assert_false(story.is_telling)
	_start()
	assert_true(story.is_telling, "only that one time")


## Whoever is still hitting keys from the fight before must not miss the scene.
func test_a_key_pressed_at_the_very_start_does_not_skip() -> void:
	_start()
	await _press_key()
	assert_true(story.is_telling)


func test_a_scene_can_be_paused_even_before_the_run_began() -> void:
	_start()
	run._pause()
	assert_true(get_tree().paused)
	(run.get_node("PauseScreen") as PauseScreen).close()
	assert_false(get_tree().paused)


func test_the_golem_rises_in_a_scene_of_ten_seconds() -> void:
	_meet_boss()
	assert_true(story.is_telling)
	await wait_seconds(5.5)
	_assert_heard([GolemRising.GATE, GolemRising.CANDLES, GolemRising.CRACKS])
	assert_null(run._boss, "the rules wait")
	assert_eq(run._player.is_physics_processing(), false)
	await wait_seconds(1.5)
	assert_not_null(run._boss)
	assert_true(story.is_telling)
	assert_false(run._player.is_physics_processing())
	await wait_seconds(3.5)
	assert_false(story.is_telling)
	_assert_fight_goes_on()
	assert_eq(run._session.hearts.current, run._session.hearts.maximum)


func test_skipping_before_the_golem_rises_leads_into_the_fight() -> void:
	_meet_boss()
	await _skip()
	assert_false(story.is_telling)
	await wait_seconds(0.2)
	assert_not_null(run._boss)
	await wait_seconds(1.5)
	_assert_fight_goes_on()


func _assert_fight_goes_on() -> void:
	assert_true(run._player.is_physics_processing())
	assert_true(run.is_physics_processing())
	assert_true((run.get_node("RunHud") as CanvasLayer).visible)
	assert_same(run._camera.target, run._player)
	for candle in run._room.candles():
		assert_gt(candle.light_energy, 2.0)


func test_nothing_of_a_scene_stays_behind() -> void:
	_meet_boss()
	await _skip()
	await wait_seconds(BossEntrance.LEAVE_SECONDS + 0.3)
	assert_eq(story.get_child_count(), 0)


func test_a_golem_met_before_rises_at_once() -> void:
	store.progress.remember_seen(Story.GOLEM_RISES)
	_meet_boss()
	assert_false(story.is_telling)
	assert_true(run._player.is_physics_processing())


func test_the_first_light_comes_before_the_result() -> void:
	_start(Run.SWORDS[0])
	var result: CanvasLayer = run.get_node("RunEndScreen")
	run._on_boss_gone(Vector3(2.0, 0.0, -1.0))
	assert_true(story.is_telling)
	assert_true(run._camera.target.global_position.is_equal_approx(Vector3(2.0, 0.0, -1.0)))
	await wait_seconds(ShardRise.SECONDS + 0.5)
	assert_true(story.is_telling, "the pictures follow the shard")
	_assert_heard([ShardRise.CHIMES, ShardRise.AWAKENING])
	assert_same(run._camera.target, run._player)
	assert_false(result.visible)
	await _press_key()
	assert_true(result.visible)
	assert_same(run._camera.target, run._player)


func test_a_second_victory_shows_the_result_at_once() -> void:
	store.progress.remember_seen(Story.GOLEM_FALLS)
	_start(Run.SWORDS[0])
	run._on_boss_gone(Vector3.ZERO)
	assert_true((run.get_node("RunEndScreen") as CanvasLayer).visible)


func test_the_ramparts_have_an_opening_of_their_own() -> void:
	Run._chapter = ChapterCatalog.FROZEN_RAMPARTS
	_start()
	assert_true(story.is_telling)
	await _skip()
	assert_true(_is_choosing_sword())


func test_the_commander_breaks_out_of_his_statue() -> void:
	_meet_boss(ChapterCatalog.FROZEN_RAMPARTS)
	assert_true(story.is_telling)
	assert_true(store.progress.has_seen(Story.COMMANDER_RISES))
	await wait_seconds(CommanderRising.SECONDS_UNTIL_RISE - 0.5)
	_assert_heard([CommanderRising.GATE, CommanderRising.FROST, CommanderRising.CRACKING])
	assert_null(run._boss, "the rules wait")
	var scene: CommanderRising = story.find_children("*", "CommanderRising", false, false)[0]
	assert_true((scene.get_node("Statue") as Node3D).visible)
	await wait_seconds(1.0)
	assert_not_null(run._boss)
	assert_false((scene.get_node("Statue") as Node3D).visible, "there is only one of him")
	await wait_seconds(BossEntrance.ROAR_SECONDS)
	assert_false(story.is_telling)
	_assert_fight_goes_on()
	assert_eq(run._session.hearts.current, run._session.hearts.maximum)


func test_skipping_the_statue_leads_into_the_fight() -> void:
	_meet_boss(ChapterCatalog.FROZEN_RAMPARTS)
	await _skip()
	assert_false(story.is_telling)
	await wait_seconds(BossEntrance.LEAVE_SECONDS + 1.0)
	assert_not_null(run._boss)
	assert_eq(story.get_child_count(), 0)
	_assert_fight_goes_on()


func test_the_awakening_comes_before_the_result() -> void:
	Run._chapter = ChapterCatalog.FROZEN_RAMPARTS
	_start(Run.SWORDS[0])
	run._on_boss_gone(Vector3.ZERO)
	assert_true(story.is_telling)
	assert_true(store.progress.has_seen(Story.COMMANDER_FALLS))
	await wait_seconds(ShardRise.SECONDS + 0.5)
	assert_true(story.is_telling, "the pictures follow the shard")
	await _press_key()
	assert_true((run.get_node("RunEndScreen") as CanvasLayer).visible)
