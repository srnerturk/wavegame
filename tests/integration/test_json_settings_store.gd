extends GutTest
## Choices survive the end of the game, and a broken file does not stop it.

var path: String
var store: JsonSettingsStore


func before_each() -> void:
	path = OS.get_temp_dir().path_join("settings_test_%d.json" % Time.get_ticks_usec())
	store = JsonSettingsStore.new(path)


func after_each() -> void:
	for suffix: String in ["", ".backup", ".draft"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)


func _write(text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_without_a_file_there_is_nothing_to_load() -> void:
	assert_null(store.load_settings())


func test_every_choice_comes_back() -> void:
	var settings := Settings.new()
	settings.language = "tr"
	settings.music_volume = 3
	settings.effects_volume = 0
	settings.interface_volume = 7
	settings.shake = Settings.Shake.LITTLE
	settings.has_soft_flashes = true
	settings.is_fullscreen = false
	settings.picture_height = 1080
	settings.has_free_frame_rate = true
	store.save_settings(settings)
	var loaded := store.load_settings()
	assert_eq(loaded.language, "tr")
	assert_eq(loaded.music_volume, 3)
	assert_eq(loaded.effects_volume, 0)
	assert_eq(loaded.interface_volume, 7)
	assert_eq(loaded.shake, Settings.Shake.LITTLE)
	assert_true(loaded.has_soft_flashes)
	assert_false(loaded.is_fullscreen)
	assert_eq(loaded.picture_height, 1080)
	assert_true(loaded.has_free_frame_rate)


func test_a_broken_file_is_set_aside(
	text: String = use_parameters(["{ nonsense", "[]", '{"version": 99}', '{"version": 1, "music_volume": "loud"}'])
) -> void:
	_write(text)
	assert_null(store.load_settings())
	assert_eq(FileAccess.get_file_as_string(path + ".backup"), text)


func test_a_choice_the_file_does_not_know_keeps_its_default() -> void:
	_write('{"version": 1, "music_volume": 2}')
	var loaded := store.load_settings()
	assert_eq(loaded.music_volume, 2)
	assert_eq(loaded.effects_volume, Settings.LOUDEST)
