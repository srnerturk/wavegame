class_name MainMenu
extends Node
## Where the game begins: the knight raises the last light over the ruined city.

signal run_chosen(chapter: StringName, level: int)

const PATH := "res://game/menu/main_menu.tscn"
const RUN_PATH := "res://game/run/run.tscn"

## Set it before the menu enters the tree to read progress from somewhere else.
var progress_store: ProgressStore

@onready var _start: Button = %Start
@onready var _chapter_screen: ChapterScreen = $ChapterScreen
@onready var _candle_screen: CandleScreen = $CandleScreen
@onready var _achievements_screen: AchievementsScreen = $AchievementsScreen
@onready var _settings_screen: SettingsScreen = $SettingsScreen
@onready var _how_to_screen: HowToPlayScreen = $HowToPlayScreen


func _ready() -> void:
	# Only the game itself, started as such, touches the player's own choices.
	if get_tree().current_scene == self:
		Preferences.keep_in(JsonSettingsStore.new(PreferenceKeeper.PATH))
		progress_store = JsonProgressStore.new(Run.SAVE_PATH)
	elif progress_store == null:
		progress_store = MemoryProgressStore.new()
	(%Version as Label).text = "v" + str(ProjectSettings.get_setting("application/config/version"))
	Music.play(MusicPlayer.Mood.CALM)
	_start.pressed.connect(_choose_chapter)
	_chapter_screen.chosen.connect(run_chosen.emit)
	_chapter_screen.prologue_chosen.connect(_play_prologue)
	run_chosen.connect(_begin)
	(%Achievements as Button).pressed.connect(
		func() -> void: _achievements_screen.open_for(progress_store.load_progress()))
	(%Candles as Button).pressed.connect(_visit_candle_maker)
	(%HowTo as Button).pressed.connect(_how_to_screen.open)
	(%Settings as Button).pressed.connect(_settings_screen.open)
	(%Quit as Button).pressed.connect(get_tree().quit)
	MenuScreen.tie_together([_start, %Candles, %Achievements, %HowTo, %Settings, %Quit])
	_start.grab_focus()


func _visit_candle_maker() -> void:
	var progress := progress_store.load_progress()
	var save := progress_store.save_progress.bind(progress)
	_candle_screen.lit.connect(save)
	_candle_screen.closed.connect(_candle_screen.lit.disconnect.bind(save), CONNECT_ONE_SHOT)
	_candle_screen.open_for(progress)


## A new player has nothing to choose from yet and wakes up in the grave.
func _choose_chapter() -> void:
	var progress := progress_store.load_progress()
	if progress.needs_prologue:
		_play_prologue()
	else:
		_chapter_screen.open_for(progress)


func _play_prologue() -> void:
	run_chosen.emit(ChapterCatalog.CRYPT, 1)


## What the next runs play, until something else is chosen.
static func prepare_run(chapter: StringName, level: int) -> void:
	Run._chapter = chapter
	Run._level = level


func _begin(chapter: StringName, level: int) -> void:
	prepare_run(chapter, level)
	get_tree().change_scene_to_file(RUN_PATH)
