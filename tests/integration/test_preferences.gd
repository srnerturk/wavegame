extends GutTest
## What the player chooses is heard and seen at once, and kept.

var preferences: PreferenceKeeper
var _language: String


class MemoryStore:
	extends SettingsStore

	var kept: Settings
	var saves := 0

	func load_settings() -> Settings:
		return kept

	func save_settings(settings: Settings) -> void:
		kept = settings
		saves += 1


func before_each() -> void:
	_language = TranslationServer.get_locale()
	preferences = PreferenceKeeper.new()
	add_child_autofree(preferences)


func after_each() -> void:
	TranslationServer.set_locale(_language)
	for channel: StringName in PreferenceKeeper.CHANNELS:
		_set_bus(channel, 0.0, false)
	Preferences.settings.shake = Settings.Shake.FULL
	Preferences.settings.has_soft_flashes = false


func _set_bus(channel: StringName, volume_db: float, is_mute: bool) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(channel), volume_db)
	AudioServer.set_bus_mute(AudioServer.get_bus_index(channel), is_mute)


func _volume(channel: StringName) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(channel))


func test_volumes_reach_their_channels() -> void:
	preferences.settings.music_volume = 5
	assert_almost_eq(_volume(&"Music"), linear_to_db(0.5), 0.01)
	assert_almost_eq(_volume(&"Effects"), 0.0, 0.01)
	preferences.settings.effects_volume = 0
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Effects")))
	preferences.settings.effects_volume = 1
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Effects")))


func test_the_language_changes_at_once(language: String = use_parameters(["tr", "en"])) -> void:
	preferences.settings.language = "en" if language == "tr" else "tr"
	preferences.settings.language = language
	assert_eq(TranslationServer.get_locale(), language)


func test_a_change_is_kept() -> void:
	var store := MemoryStore.new()
	preferences.keep_in(store)
	preferences.settings.music_volume = 4
	assert_eq(store.saves, 1)
	assert_eq(store.kept.music_volume, 4)


func test_what_was_kept_is_back_the_next_time() -> void:
	var store := MemoryStore.new()
	store.kept = Settings.new()
	store.kept.music_volume = 2
	preferences.keep_in(store)
	assert_eq(preferences.settings.music_volume, 2)
	assert_almost_eq(_volume(&"Music"), linear_to_db(0.2), 0.01)
	assert_eq(store.saves, 0, "loading is not a change")


func test_the_shaking_follows_the_choice(
	params: Array = use_parameters([[Settings.Shake.OFF, 0.0], [Settings.Shake.LITTLE, 0.4], [Settings.Shake.FULL, 1.0]])
) -> void:
	Preferences.settings.shake = params[0]
	var camera := Camera3D.new()
	var shake := CameraShake.new()
	camera.add_child(shake)
	add_child_autofree(camera)
	shake.shake(1.0)
	var widest := 0.0
	for i in 200:
		shake._process(0.0)
		widest = maxf(widest, absf(camera.h_offset))
	assert_between(widest, params[1] * 0.8, params[1])


func test_soft_flashes_are_dimmer_but_not_gone() -> void:
	Preferences.settings.has_soft_flashes = true
	assert_between(Preferences.flash_share, 0.1, 0.5)
	var beam := BeamEffect.create(
		PlacedBeam.new(ArcBeam.new(4.0, 120.0, 10, false), Vector2.ZERO, Vector2.RIGHT), 0, 1.0)
	add_child_autofree(beam)
	var light: OmniLight3D = beam.find_children("*", "OmniLight3D", true, false)[0]
	assert_almost_eq(light.light_energy, BeamEffect.LIGHT_ENERGY * Preferences.flash_share, 0.01)


func test_the_frame_rate_follows_the_choice() -> void:
	preferences.settings.has_free_frame_rate = true
	assert_eq(Engine.max_fps, 0)
	preferences.settings.has_free_frame_rate = false
	assert_eq(Engine.max_fps, 60)
	assert_eq(Engine.physics_ticks_per_second, 60)
	Engine.max_fps = 0
