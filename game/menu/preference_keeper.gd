class_name PreferenceKeeper
extends Node
## Puts the player's choices into effect and keeps them. In the game it is the autoload Preferences.

const PATH := "user://settings.json"
## Which choice each channel follows.
const CHANNELS: Dictionary[StringName, StringName] = {
	&"Music": &"music_volume", &"Effects": &"effects_volume", &"Interface": &"interface_volume"
}
const SOFT_FLASH_SHARE := 0.3

var settings := Settings.new()

## How bright a sudden light may be.
var flash_share: float:
	get:
		return SOFT_FLASH_SHARE if settings.has_soft_flashes else 1.0

var _store: SettingsStore
## The window as it was last asked for. The player may have pulled it to another size since.
var _window_choice := []


## Until something is kept, nothing changes and nothing is written: tests and bots stay on their own.
func _ready() -> void:
	settings.changed.connect(_on_changed)
	get_window().size_changed.connect(_fit_world)


## Takes over what the store holds and keeps every later change in it.
func keep_in(store: SettingsStore) -> void:
	_store = null
	settings.changed.disconnect(_on_changed)
	var kept := store.load_settings()
	if kept:
		settings = kept
	else:
		settings.language = Settings.language_for(OS.get_locale())
		settings.picture_height = Settings.picture_height_for(screen_height())
	settings.changed.connect(_on_changed)
	_store = store
	_apply()


func screen_height() -> int:
	return DisplayServer.screen_get_size(get_window().current_screen).y


func _on_changed() -> void:
	_apply()
	if _store:
		_store.save_settings(settings)


func _apply() -> void:
	if TranslationServer.get_locale() != settings.language:
		TranslationServer.set_locale(settings.language)
	for channel in CHANNELS:
		var index := AudioServer.get_bus_index(channel)
		var volume: int = settings.get(CHANNELS[channel])
		AudioServer.set_bus_mute(index, volume == 0)
		if volume > 0:
			AudioServer.set_bus_volume_db(index, linear_to_db(float(volume) / Settings.LOUDEST))
	_apply_frame_rate()
	if DisplayServer.get_name() != "headless":
		_apply_window()
		_fit_world()


func _apply_frame_rate() -> void:
	var is_free := settings.has_free_frame_rate
	Engine.max_fps = PicturePlan.most_frames(is_free)
	Engine.physics_ticks_per_second = PicturePlan.steps_per_second(is_free, DisplayServer.screen_get_refresh_rate())


func _apply_window() -> void:
	var choice := [settings.is_fullscreen, settings.picture_height]
	if choice == _window_choice or Engine.is_embedded_in_editor():
		return
	_window_choice = choice
	var window := get_window()
	if settings.is_fullscreen:
		window.mode = Window.MODE_FULLSCREEN
		return
	window.mode = Window.MODE_WINDOWED
	window.size = PicturePlan.window_size(
		settings.picture_height, DisplayServer.screen_get_usable_rect(window.current_screen).size)
	window.move_to_center()


func _fit_world() -> void:
	var window := get_window()
	var share := PicturePlan.world_scale(settings.picture_height, window.size.y)
	# The sharper way to enlarge works only on a smaller picture.
	window.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if share < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	window.scaling_3d_scale = share
