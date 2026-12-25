extends GutTest
## The rules of the prologue: lessons instead of waves, one room and its boss, and nobody can lose.

const Deed := Lesson.Deed
const State := RunSession.State

var run: RunSession
var _next_id := 0


func before_each() -> void:
	run = _start(ChapterCatalog.prologue())


func _start(chapter: Chapter) -> RunSession:
	return RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(), chapter,
		Difficulty.at(1), ScriptedRandom.new([0]))


func _come_out() -> Array[StringName]:
	var came: Array[StringName] = []
	for i in 200:
		for kind in run.tick(0.05):
			came.append(kind)
			_next_id += 1
			run.add_enemy(_next_id, kind)
	return came


## By something that is neither the sword nor a deed.
func _slay_everybody() -> void:
	var ids: Array[int] = []
	ids.assign(range(1, _next_id + 1))
	for i in 10:
		run.hazard_struck(ids)


func _finish_series() -> void:
	run.strike(Swing.single(ArcBeam.new(4.0, 120.0, 10, true), Vector2.ZERO, Vector2.RIGHT), [])


func _throw() -> void:
	run.tick(5.0)
	assert_not_null(run.try_second_move(Vector2.ZERO, Vector2.RIGHT))


## Until this lesson is the current one.
func _learn_until(id: StringName) -> void:
	for attempt in 12:
		if run.course.is_over or run.course.current.id == id:
			return
		var lesson := run.course.current
		_come_out()
		_slay_everybody()
		if run.course.current != lesson:
			continue
		match lesson.deed:
			Deed.MEET: run.course.tell(Deed.MEET)
			Deed.DASH: run.dash_began()
			Deed.FINISHER: _finish_series()
			Deed.SECOND_MOVE: _throw()
			Deed.SPECIAL: run.try_special(Vector2.ZERO, Vector2.RIGHT)


func _go_to_boss() -> void:
	_learn_until(&"none")
	run.enter_door()


func test_it_is_found_but_belongs_to_no_list_of_chapters() -> void:
	assert_same(ChapterCatalog.find(ChapterCatalog.CRYPT), ChapterCatalog.prologue())
	assert_does_not_have(ChapterCatalog.all(), ChapterCatalog.prologue())
	assert_false(ChapterCatalog.is_last(ChapterCatalog.prologue()))


func test_the_lessons_come_in_the_order_of_the_plan() -> void:
	var lessons := ChapterCatalog.prologue().lessons
	assert_eq(lessons.map(func(lesson: Lesson) -> StringName: return lesson.id),
		[&"walk", &"dash", &"strike", &"dodge", &"throw", &"special"])
	assert_eq(lessons.map(func(lesson: Lesson) -> int: return lesson.section), [1, 1, 2, 2, 3, 3])
	assert_eq(lessons.map(func(lesson: Lesson) -> int: return lesson.times), [1, 2, 1, 3, 1, 1])
	assert_eq(lessons.map(func(lesson: Lesson) -> int: return lesson.foes.size()), [0, 0, 0, 3, 2, 16])
	assert_eq(lessons.map(func(lesson: Lesson) -> bool: return lesson.opens_gate),
		[false, true, false, true, false, false])


func test_only_the_prologue_teaches() -> void:
	assert_not_null(run.course)
	assert_null(_start(ChapterCatalog.first()).course)


func test_there_is_one_room_and_then_the_boss_with_nothing_in_between() -> void:
	assert_eq(run.layout, &"crypt")
	_learn_until(&"none")
	assert_eq(run.state, State.DOOR_OPEN)
	assert_false(run.offers_hard_door)
	assert_false(run.offers_chest)
	run.enter_door()
	assert_eq(run.state, State.FIGHTING)
	assert_true(run.is_boss_fight)
	assert_eq(run.layout, &"crypt_hall")
	assert_eq(_come_out(), [EnemyCatalog.GRAVEDIGGER] as Array[StringName])


func test_enemies_come_only_for_the_lesson_that_needs_them() -> void:
	assert_eq(_come_out().size(), 0)
	_learn_until(&"dodge")
	assert_eq(_come_out(), [EnemyCatalog.RUNNER, EnemyCatalog.RUNNER, EnemyCatalog.RUNNER] as Array[StringName])
	assert_eq(run.course.current.id, &"dodge")
	_slay_everybody()
	assert_eq(_come_out(), [EnemyCatalog.ARCHER, EnemyCatalog.ARCHER] as Array[StringName])


func test_nobody_waits_for_a_second_move_that_came_too_early() -> void:
	_learn_until(&"strike")
	_throw()
	_learn_until(&"throw")
	_come_out()
	_slay_everybody()
	assert_eq(run.state, State.FIGHTING, "the archers alone are not the lesson")
	_throw()
	assert_eq(run.course.current.id, &"special")


func test_the_light_is_full_until_it_was_used_for_the_lesson() -> void:
	assert_false(run.is_special_ready)
	_learn_until(&"special")
	run.tick(0.01)
	assert_true(run.is_special_ready)
	run._charge.try_spend()
	run.tick(0.01)
	assert_true(run.is_special_ready, "whatever took it, it comes back")
	run.try_special(Vector2.ZERO, Vector2.RIGHT)
	run.tick(0.01)
	assert_false(run.is_special_ready, "it was used")
	assert_eq(run.state, State.FIGHTING, "they still have to fall")
	_come_out()
	_slay_everybody()
	assert_eq(run.state, State.DOOR_OPEN)


func test_the_room_lights_up_lesson_by_lesson() -> void:
	assert_eq(run.room_progress, 0.0)
	_learn_until(&"dodge")
	assert_almost_eq(run.room_progress, 0.5, 0.001)


func test_the_last_heart_brings_all_the_others_back() -> void:
	watch_signals(run)
	for i in run.hearts.maximum - 1:
		run.player_was_hit()
	assert_eq(run.hearts.current, 1)
	assert_eq(run.player_was_hit(true, &"trap"), Hearts.Outcome.HURT)
	assert_true(run.hearts.is_full)
	assert_eq(run.state, State.FIGHTING)
	assert_signal_emitted_with_parameters(run, "player_hurt", [&"trap", 1])


func test_nobody_dies_in_front_of_the_boss_either() -> void:
	_go_to_boss()
	for i in 20:
		run.player_was_hit(true)
	assert_eq(run.state, State.FIGHTING)


func test_there_is_no_gold_and_no_critical_blow() -> void:
	_learn_until(&"dodge")
	_come_out()
	_slay_everybody()
	assert_eq(run.wallet.balance, 0)
	assert_false(run.fight.try_swing(Vector2.ZERO, Vector2.RIGHT).is_critical)
	assert_true(_start(ChapterCatalog.first()).fight.try_swing(Vector2.ZERO, Vector2.RIGHT).is_critical)


func test_the_gravedigger_has_one_stage_and_gives_up_in_the_end() -> void:
	_go_to_boss()
	_come_out()
	assert_eq(run.fight.boss.stages.thresholds.size(), 0)
	run.tick(BossStages.CHANGE_SECONDS)
	for i in 200:
		run.hazard_struck([_next_id])
	assert_true(run.did_win)
	assert_eq(run.state, State.ENDED)
