extends StoryTest
## The scenes of the story inside a real run: when they are told, how they end, what they leave behind.


func test_the_opening_comes_before_the_first_sword() -> void:
	_start()
	assert_true(story.is_telling)
	assert_false(_is_choosing_sword())
	await _skip()
	assert_false(story.is_telling)
	assert_true(_is_choosing_sword())


func test_every_run_from_the_menu_begins_with_the_opening(
	chapter: StringName = use_parameters([
		ChapterCatalog.FADING_CATHEDRAL, ChapterCatalog.FROZEN_RAMPARTS, ChapterCatalog.SUNKEN_LIBRARY,
		ChapterCatalog.BROKEN_PALACE])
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


## Turning the sound up is no wish to miss the story.
func test_only_the_keys_that_are_meant_lead_on(
	key: Key = use_parameters([KEY_VOLUMEUP, KEY_VOLUMEDOWN, KEY_VOLUMEMUTE, KEY_G, KEY_F12, KEY_TAB])
) -> void:
	var prompt: SkipPrompt = load("res://game/cinematics/skip_prompt.tscn").instantiate()
	add_child_autofree(prompt)
	watch_signals(prompt)
	await wait_seconds(SkipPrompt.GRACE_SECONDS + 0.1)
	await _press_key(key)
	assert_signal_not_emitted(prompt, "advanced")
	assert_signal_not_emitted(prompt, "skipped")


func test_space_and_enter_lead_on(key: Key = use_parameters([KEY_SPACE, KEY_ENTER])) -> void:
	var prompt: SkipPrompt = load("res://game/cinematics/skip_prompt.tscn").instantiate()
	add_child_autofree(prompt)
	watch_signals(prompt)
	await wait_seconds(SkipPrompt.GRACE_SECONDS + 0.1)
	await _press_key(key)
	assert_signal_emitted(prompt, "advanced")


func test_a_scene_can_be_paused_even_before_the_run_began() -> void:
	_start()
	run._pause()
	assert_true(get_tree().paused)
	(run.get_node("PauseScreen") as PauseScreen).close()
	assert_false(get_tree().paused)


func test_the_golem_rises_and_talks_before_it_fights() -> void:
	_meet_boss()
	assert_true(story.is_telling)
	await wait_seconds(5.5)
	_assert_heard([GolemRising.GATE, GolemRising.CANDLES, GolemRising.CRACKS])
	assert_null(run._boss, "the rules wait")
	await wait_seconds(1.5)
	assert_not_null(run._boss)
	await wait_seconds(3.5)
	assert_not_null(_talk())
	assert_false(run._player.is_physics_processing())
	await wait_seconds(3.0)
	assert_eq(run._session.hearts.current, run._session.hearts.maximum, "it waits for the reader")
	await _read_on()
	assert_false(story.is_telling)
	_assert_fight_goes_on()


func test_a_key_leads_on_to_the_talk_and_not_past_it() -> void:
	_meet_boss()
	await wait_seconds(SkipPrompt.GRACE_SECONDS + 0.1)
	await _press_key()
	assert_true(story.is_telling)
	await _press_key()
	assert_null(_talk(), "nobody is there yet")
	assert_true(await wait_until(func() -> bool: return run._boss != null, 2.0))
	await _press_key()
	assert_not_null(_talk())
	assert_eq(_talk()._bubble._line.speaker, EnemyCatalog.EMBER_GOLEM)
	await _skip()
	assert_false(story.is_telling)
	assert_null(_talk())


func test_skipping_before_the_golem_rises_leads_into_the_fight() -> void:
	_meet_boss()
	await _skip()
	assert_false(story.is_telling)
	await wait_seconds(0.2)
	assert_not_null(run._boss)
	await wait_seconds(1.5)
	_assert_fight_goes_on()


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
	assert_true(await wait_until(func() -> bool: return _talk() != null, 2.0))
	assert_eq(_talk()._bubble._line.speaker, EnemyCatalog.EMBER_GOLEM, "it calls out while the fight goes on")


func test_the_fallen_golem_talks_before_its_light_goes_into_the_sword() -> void:
	_start(Run.SWORDS[0])
	var result: CanvasLayer = run.get_node("RunEndScreen")
	run._on_boss_gone(Vector3(2.0, 0.0, -1.0))
	assert_true(story.is_telling)
	await wait_seconds(ShardRise.RISE_SECONDS + 0.2)
	_assert_heard([ShardRise.CHIMES])
	assert_not_null(_talk())
	await _read_on()
	assert_true(story.is_telling)
	await wait_seconds(ShardRise.FLIGHT_SECONDS + ShardRise.REST_SECONDS + 0.3)
	_assert_heard([ShardRise.AWAKENING])
	assert_eq(story.find_children("*", "PictureScene", true, false).size(), 1)
	assert_same(run._camera.target, run._player)
	assert_false(result.visible)
	await _press_key(KEY_ESCAPE)
	assert_true(result.visible)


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
	assert_eq(_talk()._bubble._line.speaker, EnemyCatalog.DAWNLESS_COMMANDER)
	await _read_on()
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
	await _skip()
	assert_true((run.get_node("RunEndScreen") as CanvasLayer).visible)


func _false_sages(scene: SageRising) -> Array[Node]:
	return scene.find_children("False*", "CharacterModel", false, false)


func test_the_sage_rises_between_two_images_that_go_before_the_fight() -> void:
	_meet_boss(ChapterCatalog.SUNKEN_LIBRARY)
	assert_true(store.progress.has_seen(Story.SAGE_RISES))
	var scene: SageRising = story.find_children("*", "SageRising", false, false)[0]
	await wait_seconds(SageRising.SECONDS_UNTIL_RISE - 0.5)
	assert_null(run._boss, "the rules wait")
	assert_false(run._room.candelabra().any(func(one: VotiveCandles) -> bool: return one.is_lit))
	assert_false(_false_sages(scene).any(func(one: CharacterModel) -> bool: return one.visible))
	await wait_seconds(1.0)
	assert_not_null(run._boss)
	assert_eq(_false_sages(scene).filter(func(one: CharacterModel) -> bool: return one.visible).size(), 2)
	await wait_seconds(BossEntrance.ROAR_SECONDS)
	assert_eq(_talk()._bubble._line.speaker, EnemyCatalog.SHADOW_SAGE)
	await _read_on()
	assert_false(story.is_telling)
	assert_false(_false_sages(scene).any(func(one: CharacterModel) -> bool: return one.visible))
	_assert_fight_goes_on()


func test_skipping_his_images_leads_into_the_fight() -> void:
	_meet_boss(ChapterCatalog.SUNKEN_LIBRARY)
	await _skip()
	assert_false(story.is_telling)
	await wait_seconds(BossEntrance.LEAVE_SECONDS + 1.0)
	assert_not_null(run._boss)
	assert_eq(story.get_child_count(), 0)
	_assert_fight_goes_on()


func test_the_light_returns_before_the_result() -> void:
	Run._chapter = ChapterCatalog.SUNKEN_LIBRARY
	_start(Run.SWORDS[0])
	run._on_boss_gone(Vector3.ZERO)
	assert_true(story.is_telling)
	assert_true(store.progress.has_seen(Story.SAGE_FALLS))
	await _skip()
	assert_true((run.get_node("RunEndScreen") as CanvasLayer).visible)
