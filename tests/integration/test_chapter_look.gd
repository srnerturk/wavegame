extends GutTest
## Each chapter has its own sky, light and weather.

var run: Run


func after_each() -> void:
	Run._sword = null
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _start(chapter: StringName) -> void:
	Run._sword = Run.SWORDS[0]
	Run._chapter = chapter
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)


func test_a_run_wears_the_look_of_its_chapter(
	chapter: StringName = use_parameters([ChapterCatalog.FADING_CATHEDRAL, ChapterCatalog.FROZEN_RAMPARTS])
) -> void:
	_start(chapter)
	var look := Run.LOOKS[run._session.chapter.id]
	assert_eq(run.get_node("WorldEnvironment").environment, look.environment)
	assert_eq(run.get_node("Sun").light_color, look.sun_color)
	assert_almost_eq(run.get_node("Sun").light_energy, look.sun_energy, 0.001)


func test_chapters_do_not_look_alike() -> void:
	var cathedral := Run.LOOKS[ChapterCatalog.FADING_CATHEDRAL]
	var ramparts := Run.LOOKS[ChapterCatalog.FROZEN_RAMPARTS]
	assert_ne(cathedral.environment, ramparts.environment)
	assert_ne(cathedral.sun_color, ramparts.sun_color)


func test_a_special_gives_the_chapters_own_light_back() -> void:
	_start(ChapterCatalog.FROZEN_RAMPARTS)
	var stage: SpecialStage = run.get_node("SpecialStage")
	stage.dim()
	await wait_seconds(SpecialStage.DIM_SECONDS + 0.1)
	assert_lt(run.get_node("Sun").light_energy, 0.3)
	stage.restore()
	await wait_seconds(SpecialStage.RESTORE_SECONDS + 0.1)
	var whole: float = Run.LOOKS[ChapterCatalog.FROZEN_RAMPARTS].sun_energy
	assert_almost_eq(run.get_node("Sun").light_energy, whole * run._room.awakening.light_share, 0.01)


func test_it_snows_all_over_the_ramparts() -> void:
	var room: Room = Run.LAYOUTS[&"rampart_terrace"].instantiate()
	add_child_autofree(room)
	var snow: Snowfall = room.find_children("*", "Snowfall", true, false)[0]
	assert_true(snow.emitting)
	assert_gte(snow.emission_box_extents.x * 2.0, room.size.x)
	assert_gte(snow.emission_box_extents.z * 2.0, room.size.y)
	assert_lt(snow.amount, 500)


func test_snow_lies_below_every_warning() -> void:
	var room: Room = Run.LAYOUTS[&"rampart_terrace"].instantiate()
	add_child_autofree(room)
	for cover: MeshInstance3D in room.get_node("Shell/Decoration").find_children("*Snow", "MeshInstance3D", false):
		var ground := room.relief.height_at(Ground.to_plane(cover.global_position))
		assert_between(cover.global_position.y - ground, 0.005, DangerMark.HEIGHT / 2.0)
