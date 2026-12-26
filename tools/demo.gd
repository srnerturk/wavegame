class_name Demo
extends Node
## Plays any chapter, level or boss at once, for trying them out. The game itself never leads here,
## and nothing that happens here is written into the player's progress or diary.
##   1, 2, 3, 4  chapter      0  prologue
##      B  straight to the boss and back      L  next level
## A chapter begins with its opening and the choice of a sword, and every key tells the story anew.

const CHAPTERS: Dictionary[Key, StringName] = {
	KEY_0: ChapterCatalog.CRYPT,
	KEY_1: ChapterCatalog.FADING_CATHEDRAL,
	KEY_2: ChapterCatalog.FROZEN_RAMPARTS,
	KEY_3: ChapterCatalog.SUNKEN_LIBRARY,
	KEY_4: ChapterCatalog.BROKEN_PALACE,
}

## Survives the reload that starts another run.
static var goes_to_boss := false
## Everything is open. The story goes on from run to run until a key is pressed.
static var store: MemoryProgressStore

var run: Run


func _ready() -> void:
	if get_tree().current_scene == self:
		Preferences.keep_in(JsonSettingsStore.new(PreferenceKeeper.PATH))
	run = (load(MainMenu.RUN_PATH) as PackedScene).instantiate()
	if store == null:
		store = MemoryProgressStore.new()
		store.load_progress().seen_scenes.clear()
	run.progress_store = store
	add_child(run)
	if not goes_to_boss:
		return
	if Run._sword:
		_go_to_boss()
	else:
		run._sword_screen.chosen.connect(_go_to_boss.unbind(1))


## The first run prepares its effects in the dark, and nobody would see the boss come.
func _go_to_boss() -> void:
	for rehearsal: Rehearsal in run.find_children("*", "Rehearsal", false, false):
		await rehearsal.over
	BossTrial.begin(run)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and choose(key.physical_keycode):
		get_tree().reload_current_scene()


## Whether the key asks for another run.
static func choose(key: Key) -> bool:
	if key in CHAPTERS:
		Run._chapter = CHAPTERS[key]
	elif key == KEY_B:
		goes_to_boss = not goes_to_boss
	elif key == KEY_L:
		Run._level = Run._level % Difficulty.HIGHEST + 1
	else:
		return false
	if key in CHAPTERS and not goes_to_boss:
		Run._sword = null
	elif Run._sword == null:
		Run._sword = Run.SWORDS[0]
	if store:
		store.load_progress().seen_scenes.clear()
	return true
