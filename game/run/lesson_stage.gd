class_name LessonStage
extends RefCounted
## Shows the lessons of the prologue: the sentence on the screen, the gates, and where enemies come out.
## What has to be done is up to the course.

var _course: LessonCourse
var _room: Room
var _hud: RunHud
var _spawner: EnemySpawner


func _init(course: LessonCourse, room: Room, hud: RunHud, spawner: EnemySpawner) -> void:
	_course = course
	_room = room
	_hud = hud
	_spawner = spawner
	course.counted.connect(_hud.show_lesson)
	course.passed.connect(_on_passed)
	course.began.connect(_present)
	_present(course.current)


func _present(lesson: Lesson) -> void:
	_spawner.entries = _room.lesson_entries(lesson.section)
	_hud.show_lesson(lesson, 0)


## The board would hang over the bubbles of a talk.
func make_room_for_talk(is_talking: bool) -> void:
	if is_talking:
		_hud.hide_lesson()
	elif _course.current:
		_hud.show_lesson(_course.current, _course.done)


func _on_passed(lesson: Lesson) -> void:
	_hud.pass_lesson()
	if lesson.opens_gate:
		_room.open_gate()
