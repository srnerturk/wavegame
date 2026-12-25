extends GutTest
## Every level of every chapter opens something of its own.

const PALACE := ChapterCatalog.BROKEN_PALACE

var progress: Progress


func before_each() -> void:
	progress = Progress.new()


func _beat(chapter: StringName, level: int) -> void:
	progress.beat_level(ChapterCatalog.find(chapter), level)


func test_all_twenty_levels_open_something_different() -> void:
	var rewards := {}
	for chapter in ChapterCatalog.all():
		for level in range(1, Difficulty.HIGHEST + 1):
			var reward := LevelRewards.of(chapter.id, level)
			assert_false(reward.is_empty(), "%s %d" % [chapter.id, level])
			rewards[reward] = true
	assert_eq(rewards.size(), 20)


func test_the_prologue_and_unknown_levels_open_nothing() -> void:
	assert_eq(LevelRewards.of(ChapterCatalog.CRYPT, 1), &"")
	assert_eq(LevelRewards.of(PALACE, 6), &"")


func test_the_same_kind_of_reward_waits_on_the_same_level() -> void:
	for chapter in ChapterCatalog.all():
		var kinds := range(2, 6).map(func(level: int) -> LevelRewards.Kind:
			return LevelRewards.kind_of(LevelRewards.of(chapter.id, level)))
		assert_eq(kinds, [
			LevelRewards.Kind.BOON, LevelRewards.Kind.PART, LevelRewards.Kind.ITEM, LevelRewards.Kind.LOOK])
	assert_eq(LevelRewards.kind_of(&"whip"), LevelRewards.Kind.WEAPON)


func test_every_item_among_the_rewards_exists() -> void:
	for chapter in ChapterCatalog.all():
		for level in range(1, Difficulty.HIGHEST + 1):
			var reward := LevelRewards.of(chapter.id, level)
			if LevelRewards.kind_of(reward) == LevelRewards.Kind.ITEM:
				assert_not_null(ItemCatalog.find(reward), reward)


func test_a_reward_opens_with_its_level() -> void:
	assert_false(progress.is_unlocked(ItemCatalog.GOLEM_HEART))
	_beat(ChapterCatalog.FADING_CATHEDRAL, 3)
	assert_false(progress.is_unlocked(ItemCatalog.GOLEM_HEART))
	_beat(ChapterCatalog.FADING_CATHEDRAL, 4)
	assert_true(progress.is_unlocked(ItemCatalog.GOLEM_HEART))


func test_the_highest_level_can_be_beaten_too() -> void:
	var cathedral := ChapterCatalog.first()
	assert_eq(progress.beaten_level(cathedral), 0)
	_beat(cathedral.id, Difficulty.HIGHEST - 1)
	assert_eq(progress.beaten_level(cathedral), Difficulty.HIGHEST - 1)
	assert_false(progress.is_unlocked(&"look_ember"))
	assert_false(progress.beat_level(cathedral, Difficulty.HIGHEST), "there is no level to open")
	assert_eq(progress.beaten_level(cathedral), Difficulty.HIGHEST)
	assert_eq(progress.open_level(cathedral), Difficulty.HIGHEST)
	assert_true(progress.is_unlocked(&"look_ember"))


func test_whoever_slew_the_golem_before_there_were_levels_has_its_first_reward() -> void:
	progress.advance(GoalCatalog.find(GoalCatalog.BOSS_SLAIN), 1)
	assert_eq(progress.beaten_level(ChapterCatalog.first()), 1)
	assert_true(progress.is_unlocked(ItemCatalog.ECHO))


func test_four_parts_make_a_pistol() -> void:
	var chapters := ChapterCatalog.all()
	for i in chapters.size():
		assert_false(progress.is_unlocked(LevelRewards.PISTOL))
		assert_eq(progress.parts_found.size(), i)
		_beat(chapters[i].id, 3)
	assert_eq(progress.parts_found, LevelRewards.PARTS)
	assert_true(progress.is_unlocked(LevelRewards.PISTOL))


func test_the_usual_look_is_always_there_and_the_others_are_earned() -> void:
	assert_eq(progress.open_looks(), [&""] as Array[StringName])
	assert_false(progress.wear(&"look_ember"))
	assert_eq(progress.look, &"")
	_beat(ChapterCatalog.FADING_CATHEDRAL, 5)
	assert_eq(progress.open_looks(), [&"", &"look_ember"] as Array[StringName])
	assert_true(progress.wear(&"look_ember"))
	assert_eq(progress.look, &"look_ember")
	assert_true(progress.wear(&""))


func test_some_looks_belong_to_goals() -> void:
	progress.advance(GoalCatalog.find(GoalCatalog.KING_FLAWLESS), 1)
	assert_eq(progress.open_looks(), [&"", &"look_dawn"] as Array[StringName])


func test_the_nearest_goals_leave_other_chapters_for_later() -> void:
	progress.advance(GoalCatalog.find(GoalCatalog.STATUES_BROKEN), 39)
	progress.advance(GoalCatalog.find(GoalCatalog.PUSHED_OVER), 3)
	var ids := progress.nearest_goals(20, PALACE).map(func(goal: Goal) -> StringName: return goal.id)
	assert_eq(ids[0], GoalCatalog.PUSHED_OVER)
	assert_gt(ids.find(GoalCatalog.STATUES_BROKEN), ids.find(GoalCatalog.SLAYER))
	assert_eq(progress.nearest_goals(1)[0].id, GoalCatalog.STATUES_BROKEN, "for every chapter alike")


func test_every_chapter_has_two_goals_of_its_own() -> void:
	for chapter in ChapterCatalog.all():
		var own := GoalCatalog.all().filter(func(goal: Goal) -> bool: return goal.chapter == chapter.id)
		assert_eq(own.size(), 2, chapter.id)


func test_a_goal_that_opens_the_reward_of_a_level_is_not_put_forward() -> void:
	var ids := progress.nearest_goals(GoalCatalog.all().size()).map(func(goal: Goal) -> StringName: return goal.unlocks)
	assert_does_not_have(ids, ItemCatalog.ECHO)
	assert_does_not_have(ids, GoalCatalog.WHIP)
	assert_has(ids, &"hammer")
