extends GutTest
## What the player may choose about sound, picture and language.


func test_everything_is_on_at_first() -> void:
	var settings := Settings.new()
	assert_eq(settings.music_volume, Settings.LOUDEST)
	assert_eq(settings.effects_volume, Settings.LOUDEST)
	assert_eq(settings.interface_volume, Settings.LOUDEST)
	assert_eq(settings.shake, Settings.Shake.FULL)
	assert_false(settings.has_soft_flashes)
	assert_true(settings.is_fullscreen)


func test_the_first_language_follows_the_computer(
	params: Array = use_parameters([["tr_TR", "tr"], ["tr", "tr"], ["en_US", "en"], ["de_DE", "en"], ["", "en"]])
) -> void:
	assert_eq(Settings.language_for(params[0]), params[1])


func test_a_value_out_of_reach_becomes_the_nearest_one() -> void:
	var settings := Settings.new()
	settings.music_volume = 14
	settings.effects_volume = -3
	settings.shake = 9 as Settings.Shake
	settings.language = "xx"
	assert_eq(settings.music_volume, Settings.LOUDEST)
	assert_eq(settings.effects_volume, 0)
	assert_eq(settings.shake, Settings.Shake.FULL)
	assert_eq(settings.language, "en")


func test_shaking_has_three_strengths() -> void:
	var settings := Settings.new()
	var strengths := []
	for shake: Settings.Shake in [Settings.Shake.OFF, Settings.Shake.LITTLE, Settings.Shake.FULL]:
		settings.shake = shake
		strengths.append(settings.shake_strength)
	assert_eq(strengths, [0.0, 0.4, 1.0])


func test_a_change_is_told_once_and_only_when_it_is_one() -> void:
	var settings := Settings.new()
	watch_signals(settings)
	settings.has_soft_flashes = true
	settings.has_soft_flashes = true
	settings.music_volume = 99
	assert_signal_emit_count(settings, "changed", 1)


func test_the_picture_starts_sharp_but_not_costly(
	params: Array = use_parameters([[720, 720], [768, 720], [1080, 1080], [1440, 1440], [2160, 1440], [2880, 1440], [600, 720]])
) -> void:
	assert_eq(Settings.picture_height_for(params[0]), params[1])


func test_no_picture_finer_than_the_screen_is_offered() -> void:
	assert_eq(Settings.picture_heights_on(1080), [720, 1080] as Array[int])
	assert_eq(Settings.picture_heights_on(2880), [720, 1080, 1440, 2160] as Array[int])
	assert_eq(Settings.picture_heights_on(600), [720] as Array[int])


func test_an_unknown_picture_height_becomes_the_nearest_one() -> void:
	var settings := Settings.new()
	settings.picture_height = 5000
	assert_eq(settings.picture_height, 2160)
	settings.picture_height = 0
	assert_eq(settings.picture_height, 720)


func test_sixty_pictures_a_second_are_enough_at_first() -> void:
	assert_false(Settings.new().has_free_frame_rate)
