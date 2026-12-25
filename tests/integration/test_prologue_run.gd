extends StoryTest
## The prologue inside a real run: from the opening pictures to the first chapter.

var diary: FakeRunDiary


func before_each() -> void:
	super()
	diary = FakeRunDiary.new()
	Run._chapter = ChapterCatalog.CRYPT


func after_each() -> void:
	super()
	Run._level = 1


func _enter() -> void:
	_start(Run.SWORDS[0])


func _start(sword: SwordResource = null) -> void:
	Run._sword = sword
	run = load("res://game/run/run.tscn").instantiate()
	run.progress_store = store
	run.run_diary = diary
	add_child_autofree(run)
	story = run.get_node("StoryStage")
	board = run.get_node("Sounds/Board")
	watch_signals(board)


func _makers() -> Array[Node]:
	return run.find_children("*", "CandleMaker", true, false)


func _hear_out() -> void:
	var maker: CandleMaker = _makers()[0]
	run._player.place_at(maker.global_position + Vector3(0.0, 0.0, 1.5))
	await wait_process_frames(2)
	var talk: Conversation = maker.find_children("*", "Conversation", true, false)[0]
	for line in 4:
		talk.advance()


func test_after_the_pictures_the_knight_wakes_with_dawn_in_the_crypt() -> void:
	Run._level = 3
	_start()
	assert_true(story.is_telling)
	await _skip()
	assert_false(_is_choosing_sword())
	assert_eq(run._session.layout, &"crypt")
	assert_eq(run._sword.id, &"dawn")
	assert_eq(run._session.difficulty.level, 1)
	assert_true(run._player.is_physics_processing())
	assert_true(run._hud.is_teaching)


func test_another_try_goes_on_without_the_pictures_and_with_dawn() -> void:
	_start(Run.SWORDS[2])
	assert_false(story.is_telling)
	assert_eq(run._sword.id, &"dawn")


func test_the_candle_maker_introduces_himself_and_the_dash_comes_next() -> void:
	_enter()
	assert_eq(_makers().size(), 1)
	assert_eq(run._session.course.current.id, &"walk")
	assert_true(run._hud._lesson.visible)
	await _hear_out()
	assert_eq(store.progress.seen_scenes, [&"cathedral_greeting_1"] as Array[StringName])
	assert_eq(run._session.course.current.id, &"dash")


func test_the_board_leaves_the_screen_to_the_talk() -> void:
	_enter()
	await wait_process_frames(2)
	var maker: CandleMaker = _makers()[0]
	run._player.place_at(maker.global_position + Vector3(0.0, 0.0, 1.5))
	assert_true(await wait_until(func() -> bool: return not run._hud._lesson.visible, 2.0))
	run._player.place_at(maker.global_position + Vector3(0.0, 0.0, CandleMaker.LEAVING_DISTANCE + 0.5))
	assert_true(await wait_until(func() -> bool: return run._hud._lesson.visible, 2.0), "nothing was learned yet")
	assert_eq(run._session.course.current.id, &"walk")


func test_he_says_the_same_to_whoever_plays_it_again() -> void:
	store.progress.remember_seen(&"cathedral_greeting_1")
	_enter()
	assert_same((_makers()[0] as CandleMaker)._talk, TalkCatalog.introduction())


func test_gates_open_and_enemies_come_out_of_their_part_of_the_room() -> void:
	_enter()
	var course := run._session.course
	assert_eq(run._spawner.entries, run._room.lesson_entries(1))
	course.tell(Lesson.Deed.MEET)
	course.tell(Lesson.Deed.DASH, 2)
	assert_eq(run._spawner.entries, run._room.lesson_entries(2))
	_assert_heard([RunSounds.GATE])
	course.tell(Lesson.Deed.FINISHER)
	assert_true(await wait_until(func() -> bool: return run._enemies.size() == 3, 2.0))


func test_the_way_out_opens_without_a_second_candle_maker() -> void:
	_enter()
	run._session._state = RunSession.State.DOOR_OPEN
	run._open_doors_if_cleared()
	assert_eq(_makers().size(), 1)


func test_nothing_is_counted_or_written_down() -> void:
	_enter()
	run._session.enemies_slain.emit(1000, RunSession.Cause.SWORD)
	run._session.room_survived.emit()
	run._session.ended.emit()
	assert_eq(store.progress.tallies.size(), 0)
	assert_eq(store.progress.best_score, 0)
	run.queue_free()
	await wait_process_frames(2)
	assert_eq(diary.records.size(), 0)


func test_the_gravedigger_climbs_out_and_talks_every_time() -> void:
	_enter()
	run._session.skip_to_boss()
	run._show_next_step()
	assert_true(story.is_telling)
	assert_true(await wait_until(func() -> bool: return _talk() != null, 6.0))
	assert_eq(_talk()._bubble._line.speaker, EnemyCatalog.GRAVEDIGGER)
	await _read_on()
	assert_false(story.is_telling)
	_assert_fight_goes_on()
	assert_false(store.progress.has_seen(Story.GRAVEDIGGER_RISES))


func test_he_gives_up_and_speaks_before_the_first_chapter_begins() -> void:
	_enter()
	run._session.skip_to_boss()
	run._show_next_step()
	await _skip()
	assert_true(await wait_until(func() -> bool: return run._boss != null, 2.0))
	await wait_seconds(BossStages.CHANGE_SECONDS + 0.2)
	var digger := run._boss
	for i in 100:
		if run._session.state == RunSession.State.ENDED:
			break
		run._on_enemies_struck([digger.get_instance_id()])
	assert_true(await wait_until(func() -> bool: return _talk() != null, 6.0))
	assert_true(is_instance_valid(digger))
	assert_eq(_talk()._bubble._line.speaker, EnemyCatalog.GRAVEDIGGER)
	assert_false(store.progress.has_seen(Story.PROLOGUE))
	await _read_on()
	await wait_seconds(Fade.HALF_SECONDS + 0.2)
	_assert_first_chapter_is_next()


func test_skipping_leads_to_the_first_chapter_too() -> void:
	_enter()
	assert_true(run._pause_screen.offers_skip)
	run._pause_screen.skip_requested.emit()
	await wait_seconds(Fade.HALF_SECONDS + 0.2)
	_assert_first_chapter_is_next()


func test_the_pictures_can_be_skipped_together_with_the_prologue() -> void:
	_start()
	run._pause_screen.skip_requested.emit()
	await wait_seconds(Fade.HALF_SECONDS + 0.2)
	_assert_first_chapter_is_next()


func test_other_chapters_offer_no_skipping() -> void:
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	_enter()
	assert_false(run._pause_screen.offers_skip)
	assert_false(run._hud.is_teaching)
	assert_eq(_makers().size(), 0)


func test_the_key_of_the_first_spell_is_shown_once_in_a_life() -> void:
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	for is_first: bool in [true, false]:
		_enter()
		run._session._state = RunSession.State.LEARNING
		run._on_spell_chosen(0)
		await wait_seconds(Fade.HALF_SECONDS + 0.1)
		assert_eq(run._hud._lesson.visible, is_first)
	assert_true(store.progress.has_seen(Story.SPELL_KEY_SHOWN))


## The next run starts from what is left here.
func _assert_first_chapter_is_next() -> void:
	assert_engine_error("current_scene", "it asked for the next run, and a test has no scene to load again")
	assert_true(store.progress.has_seen(Story.PROLOGUE))
	assert_eq(Run._chapter, ChapterCatalog.FADING_CATHEDRAL)
	assert_eq(Run._level, 1)
	run.free()
	_start(Run._sword)
	assert_false(story.is_telling)
	assert_true(_is_choosing_sword())
	run._on_sword_chosen(Run.SWORDS[1])
	assert_null(run._session.course)
	assert_eq(run._session.hearts.maximum, Difficulty.at(1).hearts)
