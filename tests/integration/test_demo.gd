extends GutTest
## The way to try out chapters and bosses, from outside the game.


func after_each() -> void:
	Demo.goes_to_boss = false
	Demo.store = null
	Run._sword = null
	Run._level = 1
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _open() -> Run:
	var demo: Demo = load("res://tools/demo.tscn").instantiate()
	add_child_autofree(demo)
	return demo.run


func test_a_key_leads_to_each_chapter_and_its_boss(
	params: Array = use_parameters([
		[KEY_0, ChapterCatalog.CRYPT],
		[KEY_1, ChapterCatalog.FADING_CATHEDRAL], [KEY_2, ChapterCatalog.FROZEN_RAMPARTS],
		[KEY_3, ChapterCatalog.SUNKEN_LIBRARY], [KEY_4, ChapterCatalog.BROKEN_PALACE]])
) -> void:
	assert_true(Demo.choose(params[0]))
	assert_true(Demo.choose(KEY_B))
	var run := _open()
	assert_eq(run._session.chapter.id, params[1])
	assert_true(run._session.is_boss_fight)


func test_b_again_leads_back_to_the_rooms() -> void:
	Demo.choose(KEY_B)
	Demo.choose(KEY_B)
	assert_false(_open()._session.is_boss_fight)


func test_with_another_sword_the_boss_still_waits() -> void:
	Demo.choose(KEY_B)
	Run._sword = null
	var run := _open()
	run._sword_screen.chosen.emit(Run.SWORDS[1])
	assert_true(run._session.is_boss_fight)


func test_the_levels_go_round_and_other_keys_do_nothing() -> void:
	for level in Difficulty.HIGHEST:
		assert_eq(Run._level, level + 1)
		Demo.choose(KEY_L)
	assert_eq(Run._level, 1)
	assert_false(Demo.choose(KEY_W))


func test_the_real_progress_stays_untouched() -> void:
	assert_true(_open().progress_store is MemoryProgressStore)


func test_the_story_is_told_and_goes_on_with_the_next_run() -> void:
	var first := _open().progress_store.load_progress()
	assert_false(first.has_seen(Story.GOLEM_RISES))
	assert_true(first.is_open(ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS)))
	first.remember_seen(Story.GOLEM_RISES)
	assert_true(_open().progress_store.load_progress().has_seen(Story.GOLEM_RISES))


func test_a_chapter_begins_with_its_opening() -> void:
	Run._sword = Run.SWORDS[1]
	Demo.choose(KEY_3)
	var run := _open()
	assert_true(run._story.is_telling)
	assert_null(run._session, "the sword is chosen afterwards")


func test_on_the_way_to_a_boss_another_chapter_goes_straight_to_its_boss() -> void:
	Demo.choose(KEY_B)
	Demo.choose(KEY_3)
	var run := _open()
	assert_true(run._session.is_boss_fight)
	assert_true(run._story.is_telling, "it is met for the first time")


func test_every_key_tells_the_story_anew() -> void:
	_open().progress_store.load_progress().remember_seen(Story.SAGE_RISES)
	Demo.choose(KEY_3)
	assert_false(Demo.store.load_progress().has_seen(Story.SAGE_RISES))


func test_the_boss_waits_until_the_effects_are_prepared() -> void:
	Demo.choose(KEY_B)
	Run._sword = null
	var run := _open()
	var rehearsal := Rehearsal.create(run._player, Run.SWORDS)
	run.add_child(rehearsal)
	run._sword_screen.chosen.emit(Run.SWORDS[1])
	assert_false(run._session.is_boss_fight, "nobody would see it come")
	rehearsal.over.emit()
	assert_true(run._session.is_boss_fight)
