class_name MainMenu
extends Node3D
## Where the game begins: the knight waits in the dungeon.

const PATH := "res://game/menu/main_menu.tscn"
const RUN_PATH := "res://game/run/run.tscn"

@export var sword: SwordResource

## Set it before the menu enters the tree to read progress from somewhere else.
var progress_store: ProgressStore

@onready var _knight: CharacterModel = $Knight
@onready var _start: Button = %Start
@onready var _watch_opening: Button = %WatchOpening
@onready var _chapter_screen: ChapterScreen = $ChapterScreen
@onready var _settings_screen: SettingsScreen = $SettingsScreen
@onready var _how_to_screen: HowToPlayScreen = $HowToPlayScreen


func _ready() -> void:
	# Only the game itself, started as such, touches the player's own choices.
	if get_tree().current_scene == self:
		Preferences.keep_in(JsonSettingsStore.new(PreferenceKeeper.PATH))
		progress_store = JsonProgressStore.new(Run.SAVE_PATH)
	elif progress_store == null:
		progress_store = MemoryProgressStore.new()
	# A run may have left the shape of another room behind.
	ReliefMap.publish(Relief.new(), Room.USUAL_SIZE)
	Music.play(MusicPlayer.Mood.CALM)
	_knight.hold(sword.model)
	_start.pressed.connect(_choose_chapter)
	_chapter_screen.chosen.connect(_begin)
	(%HowTo as Button).pressed.connect(_how_to_screen.open)
	_watch_opening.pressed.connect(_show_opening)
	(%Settings as Button).pressed.connect(_settings_screen.open)
	(%Quit as Button).pressed.connect(get_tree().quit)
	MenuScreen.tie_together([_start, _watch_opening, %HowTo, %Settings, %Quit])
	_start.grab_focus()


func _show_opening() -> void:
	var scene: PictureScene = StoryStage.PICTURES.instantiate()
	var prompt: SkipPrompt = StoryStage.PROMPT.instantiate()
	scene.reel = StoryStage.TALES[ChapterCatalog.first().id].opening
	var end := func() -> void:
		prompt.queue_free()
		scene.leave()
		Music.play(MusicPlayer.Mood.CALM)
		_watch_opening.grab_focus()
	scene.over.connect(end)
	prompt.skipped.connect(end)
	_watch_opening.release_focus()
	Music.play(MusicPlayer.Mood.SILENT)
	add_child(scene)
	add_child(prompt)


func _choose_chapter() -> void:
	_chapter_screen.open_for(progress_store.load_progress())


## What the next runs play, until something else is chosen.
static func prepare_run(chapter: StringName, level: int) -> void:
	Run._chapter = chapter
	Run._level = level


func _begin(chapter: StringName, level: int) -> void:
	prepare_run(chapter, level)
	get_tree().change_scene_to_file(RUN_PATH)
