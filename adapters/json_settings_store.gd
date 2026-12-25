class_name JsonSettingsStore
extends SettingsStore
## Keeps the choices in a file of their own, so that a damaged one never costs any progress.

const VERSION := 1
const NUMBERS: Array[StringName] = [&"music_volume", &"effects_volume", &"interface_volume", &"shake", &"picture_height"]
const SWITCHES: Array[StringName] = [&"has_soft_flashes", &"is_fullscreen", &"has_free_frame_rate"]

var _file: JsonFile


func _init(path: String) -> void:
	_file = JsonFile.new(path)


func load_settings() -> Settings:
	if not _file.exists():
		return null
	var settings := _parse(_file.read(VERSION))
	if settings == null:
		_file.set_aside()
	return settings


func save_settings(settings: Settings) -> void:
	var data := {"version": VERSION, "language": settings.language}
	for choice in NUMBERS + SWITCHES:
		data[choice] = settings.get(choice)
	_file.write(data)


## Returns null when a choice is of the wrong kind. One that is missing keeps its default.
func _parse(data: Dictionary) -> Settings:
	if data.is_empty():
		return null
	var settings := Settings.new()
	if data.has("language"):
		if not data["language"] is String:
			return null
		settings.language = data["language"]
	for choice in NUMBERS:
		if data.has(choice):
			if not data[choice] is float:
				return null
			settings.set(choice, int(data[choice]))
	for choice in SWITCHES:
		if data.has(choice):
			if not data[choice] is bool:
				return null
			settings.set(choice, data[choice])
	return settings
