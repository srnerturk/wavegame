extends GutTest
## The picture is smooth and soft in every chapter, and never blurred to get there.

const SUN := preload("res://game/rooms/sun.tscn")


func _setting(path: String) -> Variant:
	return ProjectSettings.get_setting("rendering/" + path)


func test_edges_are_smoothed_without_blurring_the_picture() -> void:
	assert_eq(_setting("anti_aliasing/quality/msaa_3d"), Viewport.MSAA_4X)
	assert_eq(_setting("anti_aliasing/quality/screen_space_aa"), Viewport.SCREEN_SPACE_AA_DISABLED)
	assert_false(_setting("anti_aliasing/quality/use_taa"))
	assert_true(_setting("anti_aliasing/quality/use_debanding"), "dark skies fall apart into bands")


func test_every_chapter_has_soft_corners_a_faint_glow_and_its_own_grading() -> void:
	for tale in Run.LOOKS:
		var sky := Run.LOOKS[tale].environment
		assert_true(sky.ssao_enabled, tale)
		assert_true(sky.glow_enabled, tale)
		assert_lt(sky.glow_intensity, 0.9, tale)
		assert_true(sky.adjustment_enabled, tale)
		assert_not_null(sky.adjustment_color_correction, tale)
		assert_true(sky.fog_enabled, "%s: the depth below the walls fades away" % tale)


## Orange ground under orange light would swallow a warning.
func test_no_chapter_lies_in_the_colour_of_danger() -> void:
	for tale in Run.LOOKS:
		var everywhere := Run.LOOKS[tale].environment.ambient_light_color
		assert_gt(everywhere.b, everywhere.r * 0.8, tale)


## A room may begin in the dark, but bodies have to be read from the first moment.
func test_no_room_begins_too_dark_to_read(layout: StringName = use_parameters(Run.LAYOUTS.keys())) -> void:
	var room: Room = autofree(Run.LAYOUTS[layout].instantiate())
	var awakening: RoomAwakening = room.find_children("*", "RoomAwakening", true, false)[0]
	assert_gte(awakening.darkest, 0.23)


func test_a_soft_sun_shines_in_the_run() -> void:
	var scene: Node = load("res://game/run/run.tscn").instantiate()
	var sun: DirectionalLight3D = scene.get_node("Sun")
	assert_eq(sun.scene_file_path, SUN.resource_path)
	assert_true(sun.shadow_enabled)
	assert_gt(sun.shadow_blur, 1.0, "the edge of a shadow is soft")
	assert_eq(sun.light_angular_distance, 0.0, "a wide sun washes the shadows of small bodies away")
	assert_eq(sun.shadow_opacity, 1.0, "a shadow keeps the feet on the ground")
	scene.free()


## Whatever lies further away than this casts no shadow, and the camera looks from afar.
func test_shadows_reach_everything_the_camera_sees() -> void:
	var sun: DirectionalLight3D = SUN.instantiate()
	assert_gt(sun.directional_shadow_max_distance * sun.directional_shadow_fade_start, IsoCamera.DISTANCE + 12.0)
	sun.free()
