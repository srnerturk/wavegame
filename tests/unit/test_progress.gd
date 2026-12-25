extends GutTest

var progress: Progress


func before_each() -> void:
	progress = Progress.new()


func test_every_goal_is_reached_exactly_at_its_target(
	goal: Goal = use_parameters(GoalCatalog.all())
) -> void:
	assert_false(progress.is_reached(goal))
	if goal.target > 1:
		assert_false(progress.advance(goal, goal.target - 1))
		assert_false(progress.is_unlocked(goal.unlocks))
	assert_true(progress.advance(goal, 1 if goal.is_lifetime else goal.target))
	assert_true(progress.is_reached(goal))
	assert_true(progress.is_unlocked(goal.unlocks))
	assert_false(progress.advance(goal, goal.target), "it is reached only once")


func test_a_lifetime_goal_adds_up_and_the_others_keep_the_best() -> void:
	var slayer := GoalCatalog.find(GoalCatalog.SLAYER)
	progress.advance(slayer, 300)
	progress.advance(slayer, 200)
	assert_eq(progress.tally_of(slayer), 500)
	var rich := GoalCatalog.find(GoalCatalog.HIGH_SCORE)
	progress.advance(rich, 300)
	progress.advance(rich, 200)
	assert_eq(progress.tally_of(rich), 300)


func test_ten_items_and_one_sword_are_there_from_the_start() -> void:
	assert_eq(progress.unlocked_items().size(), 10)
	assert_true(progress.is_unlocked(&"dawn"))
	assert_false(progress.is_unlocked(&"spear"))
	assert_false(progress.is_unlocked(&"hammer"))


func test_every_goal_opens_something_different() -> void:
	var opened := {}
	for goal in GoalCatalog.all():
		opened[goal.unlocks] = true
	assert_eq(opened.size(), GoalCatalog.all().size())


func test_complete_progress_opens_everything() -> void:
	var complete := Progress.complete()
	assert_eq(complete.unlocked_items().size(), ItemCatalog.all().size())
	assert_true(complete.is_unlocked(&"hammer"))
	assert_eq(complete.nearest_goals(3), [] as Array[Goal])


func test_the_nearest_goals_come_first() -> void:
	progress.advance(GoalCatalog.find(GoalCatalog.TRAPPER), 27)
	progress.advance(GoalCatalog.find(GoalCatalog.SLAYER), 500)
	progress.advance(GoalCatalog.find(GoalCatalog.BOSS_MET), 1)
	var ids := progress.nearest_goals(3).map(func(goal: Goal) -> StringName: return goal.id)
	assert_eq(ids.size(), 3)
	assert_eq(ids.slice(0, 2), [GoalCatalog.TRAPPER, GoalCatalog.SLAYER])


func test_the_best_score_only_rises() -> void:
	assert_true(progress.offer_score(500))
	assert_false(progress.offer_score(400))
	assert_false(progress.offer_score(500))
	assert_eq(progress.best_score, 500)


func test_a_scene_of_the_story_is_new_until_it_was_seen() -> void:
	assert_false(progress.has_seen(Story.GOLEM_RISES))
	progress.remember_seen(Story.GOLEM_RISES)
	progress.remember_seen(Story.GOLEM_RISES)
	assert_true(progress.has_seen(Story.GOLEM_RISES))
	assert_false(progress.has_seen(Story.GOLEM_FALLS))
	assert_eq(progress.seen_scenes, [Story.GOLEM_RISES] as Array[StringName])


func test_nothing_is_new_when_everything_is_open() -> void:
	for scene in Story.SCENES:
		assert_true(Progress.complete().has_seen(scene), scene)


func test_the_ramparts_open_when_the_golem_has_fallen() -> void:
	var ramparts := ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS)
	assert_true(progress.is_open(ChapterCatalog.first()))
	assert_false(progress.is_open(ramparts))
	progress.advance(GoalCatalog.find(GoalCatalog.BOSS_SLAIN), 1)
	assert_true(progress.is_open(ramparts))


func test_every_chapter_that_was_won_brought_a_piece_of_the_sun() -> void:
	assert_eq(progress.sun_pieces, 0)
	progress.beat_level(ChapterCatalog.first(), 1)
	progress.beat_level(ChapterCatalog.first(), 2)
	assert_eq(progress.sun_pieces, 1)
	assert_eq(Progress.complete().sun_pieces, ChapterCatalog.all().size())


func test_a_chapter_without_a_goal_can_be_won_too() -> void:
	var library := ChapterCatalog.find(ChapterCatalog.SUNKEN_LIBRARY)
	assert_eq(progress.open_level(library), 1)
	assert_true(progress.beat_level(library, 1))
	assert_eq(progress.open_level(library), 2)


## Whoever beat the library before the palace was there does not have to beat it again.
func test_a_chapter_can_open_with_the_beaten_level_of_the_one_before() -> void:
	var library := ChapterCatalog.find(ChapterCatalog.SUNKEN_LIBRARY)
	var palace := ChapterCatalog.find(ChapterCatalog.BROKEN_PALACE)
	assert_false(progress.is_open(palace))
	progress.beat_level(library, 1)
	assert_true(progress.is_open(palace))


func test_whoever_is_new_to_the_game_needs_the_prologue_until_it_was_played() -> void:
	assert_true(progress.needs_prologue)
	progress.remember_seen(TalkCatalog.introduction().id)
	assert_true(progress.needs_prologue, "it was left after the first talk")
	progress.remember_seen(Story.PROLOGUE)
	assert_false(progress.needs_prologue)


func test_whoever_played_before_there_was_a_prologue_does_not_need_it() -> void:
	progress.remember_seen(Story.GOLEM_RISES)
	assert_false(progress.needs_prologue, "a scene")
	progress = Progress.new()
	progress.beat_level(ChapterCatalog.first(), 1)
	assert_false(progress.needs_prologue, "a victory")
	progress = Progress.new()
	progress.advance(GoalCatalog.find(GoalCatalog.SLAYER), 1)
	assert_false(progress.needs_prologue, "a fight")
	assert_false(Progress.complete().needs_prologue)
	assert_true(Progress.complete().has_seen(Story.PROLOGUE))


func test_six_boons_are_open_from_the_start() -> void:
	assert_eq(progress.unlocked_boons().map(func(boon: Boon) -> StringName: return boon.id), [
		&"finisher_fire", &"finisher_ice", &"dash_fire", &"dash_spark", &"throw_ice", &"special_spark"])


func test_levels_open_the_rare_boons() -> void:
	progress.beat_level(ChapterCatalog.first(), 2)
	assert_has(
		progress.unlocked_boons().map(func(boon: Boon) -> StringName: return boon.id), BoonCatalog.EMBER_HEART)
	assert_eq(Progress.complete().unlocked_boons().size(), BoonCatalog.all().size())
