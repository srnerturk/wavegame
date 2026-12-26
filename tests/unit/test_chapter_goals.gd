extends GutTest
## The goals that belong to one chapter count only what is done there.

var store: FakeProgressStore
var run: RunSession
var tracker: ProgressTracker


func before_each() -> void:
	store = FakeProgressStore.new()


func _begin(chapter: StringName, level := 1) -> void:
	run = RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(),
		ChapterCatalog.find(chapter), Difficulty.at(level))
	tracker = ProgressTracker.new(run, store.load_progress(), store)


func _tally(id: StringName) -> int:
	return store.progress.tally_of(GoalCatalog.find(id))


func _meet_boss() -> void:
	run.skip_to_boss()
	run.add_enemy(1, run.chapter.boss)


func _slay_boss() -> void:
	run.tick(BossStages.CHANGE_SECONDS + 0.1)
	run.strike(
		Swing.special(ArcBeam.new(4.0, 120.0, 99999, false), Vector2.ZERO, Vector2.RIGHT),
		[ArenaSession.Target.new(1, Vector2(1, 0), 0.4)])


func test_a_boss_slain_without_a_wound() -> void:
	_begin(ChapterCatalog.FADING_CATHEDRAL)
	run.player_was_hit()
	_meet_boss()
	_slay_boss()
	assert_eq(_tally(GoalCatalog.GOLEM_FLAWLESS), 1, "wounds from before do not matter")


func test_one_wound_from_the_boss_is_too_many() -> void:
	_begin(ChapterCatalog.FADING_CATHEDRAL)
	_meet_boss()
	run.player_was_hit()
	_slay_boss()
	assert_true(run.did_win)
	assert_eq(_tally(GoalCatalog.GOLEM_FLAWLESS), 0)


func test_every_boss_has_such_a_goal() -> void:
	for chapter in ChapterCatalog.all():
		assert_eq(GoalCatalog.find(chapter.flawless_goal).chapter, chapter.id)


func test_rooms_of_the_cathedral_without_a_wound() -> void:
	_begin(ChapterCatalog.FADING_CATHEDRAL)
	run.room_survived.emit()
	assert_eq(_tally(GoalCatalog.UNTOUCHED_ROOMS), 1)
	run.player_was_hit()
	run.room_survived.emit()
	assert_eq(_tally(GoalCatalog.UNTOUCHED_ROOMS), 1)
	run.room_survived.emit()
	assert_eq(_tally(GoalCatalog.UNTOUCHED_ROOMS), 2, "the next room is a new one")
	_begin(ChapterCatalog.FROZEN_RAMPARTS)
	run.room_survived.emit()
	assert_eq(_tally(GoalCatalog.UNTOUCHED_ROOMS), 2, "elsewhere it does not count")


func test_broken_statues() -> void:
	_begin(ChapterCatalog.FROZEN_RAMPARTS)
	run.add_enemy(1, EnemyCatalog.FROZEN_SOLDIER)
	var soldier := ArenaSession.Target.new(1, Vector2(1, 0), 0.4)
	var health := EnemyCatalog.find(EnemyCatalog.FROZEN_SOLDIER).health
	var swing := Swing.single(ArcBeam.new(4.0, 120.0, health, false), Vector2.ZERO, Vector2.RIGHT)
	run.strike(swing, [soldier])
	assert_eq(_tally(GoalCatalog.STATUES_BROKEN), 0, "it only turned to ice")
	run.strike(swing, [soldier])
	assert_eq(_tally(GoalCatalog.STATUES_BROKEN), 1)


func test_found_truths() -> void:
	_begin(ChapterCatalog.SUNKEN_LIBRARY)
	run.add_enemy(1, EnemyCatalog.MIRAGE)
	for i in 2:
		run.add_enemy(2 + i, EnemyCatalog.find(EnemyCatalog.MIRAGE).image)
	run.strike(
		Swing.single(ArcBeam.new(4.0, 120.0, 1, false), Vector2.ZERO, Vector2.RIGHT),
		[ArenaSession.Target.new(1, Vector2(1, 0), 0.4)])
	assert_eq(_tally(GoalCatalog.TRUTHS_FOUND), 1)


func test_those_thrown_over_the_edge() -> void:
	_begin(ChapterCatalog.BROKEN_PALACE)
	run.add_enemy(1, EnemyCatalog.STONE_WHELP)
	run.fell(1)
	assert_eq(_tally(GoalCatalog.PUSHED_OVER), 1)


func test_the_tracker_knows_what_the_beaten_level_opened() -> void:
	_begin(ChapterCatalog.FADING_CATHEDRAL)
	assert_eq(tracker.level_reward, &"")
	_meet_boss()
	_slay_boss()
	assert_eq(tracker.level_reward, ItemCatalog.ECHO)
	_begin(ChapterCatalog.FADING_CATHEDRAL)
	_meet_boss()
	_slay_boss()
	assert_eq(tracker.level_reward, &"", "it was open already")


func test_the_last_level_brings_its_reward_without_opening_a_level() -> void:
	store.progress.beat_level(ChapterCatalog.first(), 4)
	_begin(ChapterCatalog.FADING_CATHEDRAL, 5)
	_meet_boss()
	_slay_boss()
	assert_eq(tracker.level_reward, &"look_ember")
	assert_eq(tracker.opened_level, 0)


func test_the_last_part_opens_the_pistol() -> void:
	for chapter in ChapterCatalog.all().slice(1):
		store.progress.beat_level(chapter, 3)
	store.progress.beat_level(ChapterCatalog.first(), 2)
	_begin(ChapterCatalog.FADING_CATHEDRAL, 3)
	assert_false(tracker.opened_pistol)
	_meet_boss()
	_slay_boss()
	assert_eq(tracker.level_reward, &"pistol_barrel")
	assert_true(tracker.opened_pistol)
