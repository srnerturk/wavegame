class_name LessonCourse
extends RefCounted
## Leads through lessons, one after another. Each lasts until its deed was done often enough and everybody who
## came for it has fallen, in whichever order. There is no hurry.

## Not heard for the first one, which has begun from the start.
signal began(lesson: Lesson)
## The deed was done once more, and it was needed.
signal counted(lesson: Lesson, done: int)
signal passed(lesson: Lesson)

## Null when all are passed.
var current: Lesson:
	get:
		return null if is_over else _lessons[_index]

## How often the deed of the current lesson was done.
var done: int:
	get:
		return _done

var is_over: bool:
	get:
		return _index == _lessons.size()

## From 0 to 1.
var share_passed: float:
	get:
		return float(_index) / _lessons.size()

var _lessons: Array[Lesson]
var _index := 0
var _done := 0
var _fallen := 0


func _init(lessons: Array[Lesson]) -> void:
	_lessons = lessons


## Whether the current lesson still needs this deed.
func awaits(deed: Lesson.Deed) -> bool:
	return not is_over and current.deed == deed and _done < current.times


func tell(deed: Lesson.Deed, count := 1) -> void:
	if not awaits(deed):
		return
	_done = mini(current.times, _done + count)
	counted.emit(current, _done)
	_go_on_if_passed()


func foe_died() -> void:
	if is_over:
		return
	_fallen += 1
	_go_on_if_passed()


func _go_on_if_passed() -> void:
	var lesson := current
	if _done < lesson.times or _fallen < lesson.foes.size():
		return
	_index += 1
	_done = 0
	_fallen = 0
	passed.emit(lesson)
	if not is_over:
		began.emit(current)
