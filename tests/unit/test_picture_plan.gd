extends GutTest
## How the chosen picture is brought onto the window and the screen.


func test_a_window_finer_than_the_choice_draws_the_world_smaller() -> void:
	assert_almost_eq(PicturePlan.world_scale(1440, 2880), 0.5, 0.001)
	assert_eq(PicturePlan.world_scale(2160, 1080), 1.0, "never more than the window shows")
	assert_eq(PicturePlan.world_scale(1080, 0), 1.0)


func test_a_window_is_as_large_as_the_choice_if_the_desk_has_room() -> void:
	assert_eq(PicturePlan.window_size(1080, Vector2i(2560, 1400)), Vector2i(1920, 1080))
	var squeezed: Vector2i = PicturePlan.window_size(1440, Vector2i(2560, 1300))
	assert_lte(squeezed.y, 1300)
	assert_almost_eq(float(squeezed.x) / squeezed.y, 16.0 / 9.0, 0.01)


func test_movement_keeps_up_with_the_screen() -> void:
	assert_eq(PicturePlan.steps_per_second(false, 120.0), 60)
	assert_eq(PicturePlan.steps_per_second(true, 120.0), 120)
	assert_eq(PicturePlan.steps_per_second(true, 240.0), 144)
	assert_eq(PicturePlan.steps_per_second(true, -1.0), 60, "a screen that does not tell")
	assert_eq(PicturePlan.steps_per_second(true, 50.0), 60)


func test_only_a_locked_rate_is_limited() -> void:
	assert_eq(PicturePlan.most_frames(false), 60)
	assert_eq(PicturePlan.most_frames(true), 0)
