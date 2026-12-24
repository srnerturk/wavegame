class_name PictureScene
extends CanvasLayer
## Tells a part of the story with pictures that the camera drifts over.

signal over

const LEAVE_SECONDS := 0.5

## Set it before the scene enters the tree.
var reel: StoryReel

var _picture: TextureRect
var _tween: Tween

@onready var _cover: Control = $Cover
@onready var _pictures: Control = %Pictures
@onready var _subtitle: StorySubtitle = %Subtitle
@onready var _music: AudioStreamPlayer = $Music
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_music.stream = reel.music
	_music.play()
	_tween = create_tween()
	for shot in reel.shots:
		_tween.tween_callback(_show_shot.bind(shot))
		_tween.tween_interval(shot.line_delay)
		_tween.tween_callback(_subtitle.say.bind(shot.line))
		_tween.tween_interval(shot.seconds - shot.line_delay)
	_tween.tween_callback(over.emit)


## Whatever comes next already stands behind it and shines through as it fades.
func leave() -> void:
	_tween.kill()
	var farewell := create_tween().set_parallel()
	farewell.tween_property(_cover, "modulate:a", 0.0, LEAVE_SECONDS)
	for player: AudioStreamPlayer in find_children("*", "AudioStreamPlayer"):
		farewell.tween_property(player, "volume_db", Soundboard.SILENT_DB, LEAVE_SECONDS)
	farewell.chain().tween_callback(queue_free)


func _show_shot(shot: StoryShot) -> void:
	var before := _picture
	_picture = TextureRect.new()
	_picture.texture = shot.picture
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pictures.add_child(_picture)
	_picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picture.pivot_offset = _pictures.size * shot.focus
	_picture.scale = Vector2.ONE * shot.zoom_from
	_picture.modulate.a = 0.0
	var drift := _picture.create_tween().set_parallel()
	# It drifts on while the next picture fades in over it.
	drift.tween_property(
		_picture, "scale", Vector2.ONE * shot.zoom_to, shot.seconds + shot.fade_seconds)
	drift.tween_property(_picture, "modulate:a", 1.0, shot.fade_seconds)
	if before:
		drift.tween_callback(before.queue_free).set_delay(shot.fade_seconds)
	_sound.stream = shot.sound
	_sound.play()
	_subtitle.clear()
