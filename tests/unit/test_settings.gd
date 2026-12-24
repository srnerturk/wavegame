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
