class_name SettingsScreen
extends MenuScreen
## Sound, picture and language. Every change takes effect at once, so there is nothing to save.

const MUSIC_ROW := 1
const SHAKE_ROW := 4
const PICTURE_NAMES: Dictionary[int, String] = {720: "720p", 1080: "1080p", 1440: "2K", 2160: "4K"}

@onready var _rows: VBoxContainer = %Rows
@onready var _back: Button = %Back


func _ready() -> void:
	super()
	_back.pressed.connect(close)
	_rows.add_child(SettingRow.of_choice(
		"SETTINGS_LANGUAGE", Settings.LANGUAGES.size() - 1,
		func() -> int: return Settings.LANGUAGES.find(Preferences.settings.language),
		func(value: int) -> void: Preferences.settings.language = Settings.LANGUAGES[value],
		func(_value: int) -> String: return "SETTINGS_LANGUAGE_NAME"))
	_rows.add_child(_volume("SETTINGS_MUSIC", &"music_volume"))
	_rows.add_child(_volume("SETTINGS_EFFECTS", &"effects_volume"))
	_rows.add_child(_volume("SETTINGS_INTERFACE", &"interface_volume"))
	_rows.add_child(_choice("SETTINGS_SHAKE", &"shake", Settings.Shake.FULL))
	_rows.add_child(_choice("SETTINGS_FLASHES", &"has_soft_flashes", 1))
	_rows.add_child(_choice("SETTINGS_WINDOW", &"is_fullscreen", 1))
	_rows.add_child(_picture())
	_rows.add_child(_choice("SETTINGS_FRAMES", &"has_free_frame_rate", 1))
	var choices: Array[Control] = []
	choices.assign(_rows.get_children())
	choices.append(_back)
	tie_together(choices)


func _first_choice() -> Control:
	return _rows.get_child(0)


func _volume(name_key: String, choice: StringName) -> SettingRow:
	return SettingRow.of_amount(name_key, Settings.LOUDEST, _reader(choice), _writer(choice))


## Its values are called like the setting, with their number behind.
func _choice(name_key: String, choice: StringName, last: int) -> SettingRow:
	return SettingRow.of_choice(
		name_key, last, _reader(choice), _writer(choice),
		func(value: int) -> String: return "%s_%d" % [name_key, value])


## Offers only what this screen can show.
func _picture() -> SettingRow:
	var heights := Settings.picture_heights_on(Preferences.screen_height())
	return SettingRow.of_choice(
		"SETTINGS_PICTURE", heights.size() - 1,
		func() -> int: return maxi(0, heights.find(mini(Preferences.settings.picture_height, heights.back()))),
		func(value: int) -> void: Preferences.settings.picture_height = heights[value],
		func(value: int) -> String: return PICTURE_NAMES[heights[value]])


func _reader(choice: StringName) -> Callable:
	return func() -> int: return int(Preferences.settings.get(choice))


func _writer(choice: StringName) -> Callable:
	return func(value: int) -> void: Preferences.settings.set(choice, value)
