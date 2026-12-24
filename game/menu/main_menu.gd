class_name MainMenu
extends Node3D
## Where the game begins: the knight waits in the dungeon.

const PATH := "res://game/menu/main_menu.tscn"
const RUN_PATH := "res://game/run/run.tscn"

@export var sword: SwordResource

@onready var _knight: CharacterModel = $Knight
@onready var _start: Button = %Start
@onready var _settings_screen: SettingsScreen = $SettingsScreen
@onready var _how_to_screen: HowToPlayScreen = $HowToPlayScreen


func _ready() -> void:
	# Only the game itself, started as such, touches the player's own choices.
	if get_tree().current_scene == self:
		Preferences.keep_in(JsonSettingsStore.new(PreferenceKeeper.PATH))
	Music.play(MusicPlayer.Mood.CALM)
	_knight.hold(sword.model)
	_start.pressed.connect(_begin)
	(%HowTo as Button).pressed.connect(_how_to_screen.open)
	(%Settings as Button).pressed.connect(_settings_screen.open)
	(%Quit as Button).pressed.connect(get_tree().quit)
	MenuScreen.tie_together([_start, %HowTo, %Settings, %Quit])
	_start.grab_focus()


func _begin() -> void:
	get_tree().change_scene_to_file(RUN_PATH)
