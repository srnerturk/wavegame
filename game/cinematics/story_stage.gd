class_name StoryStage
extends Node3D
## Tells the scenes of the story, each only the first time, and lets the player skip them.
## Whatever comes after a scene is called when it is over, skipped or already known.

signal heard(sound: StringName)

const OPENING_REEL := preload("res://content/story/opening.tres")
const FIRST_LIGHT_REEL := preload("res://content/story/first_light.tres")
const PICTURES := preload("res://game/cinematics/picture_scene.tscn")
const RISING := preload("res://game/cinematics/golem_rising.tscn")
const PROMPT := preload("res://game/cinematics/skip_prompt.tscn")

@export var camera: IsoCamera
@export var camera_shake: CameraShake
@export var special_stage: SpecialStage
@export var hud: RunHud
@export var player: Player

## Tells every scene again, for trying them out.
var repeats := false
var is_telling: bool:
	get:
		return _prompt != null

var _progress: Progress
var _store: ProgressStore
var _prompt: SkipPrompt
var _then: Callable
## Clears away whatever is on stage now.
var _leave: Callable


func prepare(progress: Progress, store: ProgressStore) -> void:
	_progress = progress
	_store = store


func tell_opening(then: Callable) -> void:
	if _begin(Story.OPENING, then):
		_show_pictures(OPENING_REEL)


## The golem may enter when it rises, and fight afterwards.
func tell_golem_rising(room: Room, rise: Callable, then: Callable) -> void:
	if not _is_new(Story.GOLEM_RISES):
		rise.call()
		then.call()
		return
	_begin(Story.GOLEM_RISES, then)
	var scene: GolemRising = RISING.instantiate()
	scene.prepare(room, camera_shake, special_stage)
	scene.rising.connect(hud.show)
	scene.rising.connect(rise)
	scene.heard.connect(heard.emit)
	scene.over.connect(_end)
	_leave = scene.leave
	add_child(scene)
	camera.target = scene.focus


## The shard rises where the golem fell.
func tell_first_light(place: Vector3, then: Callable) -> void:
	if not _begin(Story.GOLEM_FALLS, then):
		return
	var scene := ShardRise.create(player.sword_place())
	scene.position = place
	scene.heard.connect(heard.emit)
	scene.over.connect(func() -> void:
		camera.target = player
		scene.leave()
		_show_pictures(FIRST_LIGHT_REEL))
	_leave = scene.leave
	add_child(scene)
	camera.target = scene.focus


func _is_new(scene: StringName) -> bool:
	return repeats or not _progress.has_seen(scene)


## Goes straight on when the scene is known, and returns whether it is to be told.
func _begin(scene: StringName, then: Callable) -> bool:
	if not _is_new(scene):
		then.call()
		return false
	_progress.remember_seen(scene)
	_store.save_progress(_progress)
	_then = then
	_prompt = PROMPT.instantiate()
	_prompt.skipped.connect(_end)
	add_child(_prompt)
	hud.hide()
	Music.play(MusicPlayer.Mood.SILENT)
	return true


func _show_pictures(reel: StoryReel) -> void:
	var scene: PictureScene = PICTURES.instantiate()
	scene.reel = reel
	scene.over.connect(_end)
	_leave = scene.leave
	add_child(scene)


func _end() -> void:
	_prompt.queue_free()
	_prompt = null
	_leave.call()
	camera.target = player
	hud.show()
	_then.call()
