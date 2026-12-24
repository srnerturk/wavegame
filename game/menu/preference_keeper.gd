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


## Until something is kept, nothing changes and nothing is written: tests and bots stay on their own.
func _ready() -> void:
	settings.changed.connect(_on_changed)


## Takes over what the store holds and keeps every later change in it.
func keep_in(store: SettingsStore) -> void:
	_store = null
	settings.changed.disconnect(_on_changed)
	var kept := store.load_settings()
	if kept:
		settings = kept
	else:
		settings.language = Settings.language_for(OS.get_locale())
	settings.changed.connect(_on_changed)
	_store = store
	_apply()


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
	_apply_window()


func _apply_window() -> void:
	var mode := Window.MODE_FULLSCREEN if settings.is_fullscreen else Window.MODE_WINDOWED
	var is_shown := DisplayServer.get_name() != "headless" and not Engine.is_embedded_in_editor()
	if is_shown and get_window().mode != mode:
		get_window().mode = mode
