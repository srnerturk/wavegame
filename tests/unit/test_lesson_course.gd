extends GutTest
## The lessons of the prologue follow each other. None ends before its deed is done and its enemies are gone.

const Deed := Lesson.Deed

var course: LessonCourse


func _begin(lessons: Array[Lesson]) -> void:
	course = LessonCourse.new(lessons)
	watch_signals(course)


func _lesson(deed: Deed, times := 1, foes: Array[StringName] = []) -> Lesson:
	return Lesson.new(&"walk", deed, times, 1).against(foes)


func test_a_lesson_names_its_own_text() -> void:
	assert_eq(_lesson(Deed.MEET).text_key, "LESSON_WALK")


func test_the_next_lesson_begins_when_the_deed_was_done_often_enough() -> void:
	var first := _lesson(Deed.DASH, 2)
	var second := _lesson(Deed.MEET)
	_begin([first, second])
	assert_same(course.current, first)
	course.tell(Deed.DASH)
	assert_eq(course.done, 1)
	assert_signal_emitted_with_parameters(course, "counted", [first, 1])
	assert_signal_not_emitted(course, "passed")
	course.tell(Deed.DASH)
	assert_signal_emitted_with_parameters(course, "passed", [first])
	assert_signal_emitted_with_parameters(course, "began", [second])
	assert_same(course.current, second)
	assert_eq(course.done, 0)


func test_other_deeds_and_too_many_of_them_count_for_nothing() -> void:
	_begin([_lesson(Deed.SECOND_MOVE, 1, [EnemyCatalog.ARCHER]), _lesson(Deed.SPECIAL)])
	course.tell(Deed.DASH)
	assert_eq(course.done, 0)
	course.tell(Deed.SECOND_MOVE, 3)
	assert_eq(course.done, 1)
	course.tell(Deed.SECOND_MOVE)
	assert_signal_emit_count(course, "counted", 1)


func test_whoever_did_it_still_has_to_slay_everybody() -> void:
	_begin([_lesson(Deed.SECOND_MOVE, 1, [EnemyCatalog.ARCHER, EnemyCatalog.ARCHER])])
	course.tell(Deed.SECOND_MOVE)
	course.foe_died()
	assert_false(course.is_over)
	course.foe_died()
	assert_true(course.is_over)


func test_whoever_slew_everybody_first_can_still_do_it() -> void:
	_begin([_lesson(Deed.SECOND_MOVE, 1, [EnemyCatalog.ARCHER])])
	course.foe_died()
	assert_false(course.is_over)
	course.tell(Deed.SECOND_MOVE)
	assert_true(course.is_over)


func test_after_the_last_lesson_nothing_counts_any_more() -> void:
	_begin([_lesson(Deed.MEET)])
	assert_eq(course.share_passed, 0.0)
	course.tell(Deed.MEET)
	assert_null(course.current)
	assert_eq(course.share_passed, 1.0)
	course.tell(Deed.MEET)
	course.foe_died()
	assert_signal_emit_count(course, "passed", 1)
	assert_signal_not_emitted(course, "began")
