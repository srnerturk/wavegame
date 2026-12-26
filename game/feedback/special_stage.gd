class_name SpecialStage
extends Node
## Sets the stage for a special attack: the lights go down and the camera leans in.
## Warnings glow on their own, so they stay visible in the dark.

const DARK_SHARE := 0.15
const ZOOM_SHARE := 0.75
const DIM_SECONDS := 0.2
const RESTORE_SECONDS := 0.35
const CHANGING_PARTS: Array[StringName] = [
	&"background_color", &"ambient_light_color", &"fog_light_color", &"adjustment_saturation"]

@export var sun: DirectionalLight3D
@export var world: WorldEnvironment
@export var camera: Camera3D

## How bright the room is right now, from 0 to 1. A special dims what is left of it.
var room_light := 1.0:
	set(value):
		room_light = value
		_light_up()

## What a special leaves of every light but its own.
var stage_light := 1.0:
	set(value):
		stage_light = value
		_light_up()

var _sun_energy: float
var _ambient_energy: float
var _camera_size: float
## What the chapter wears, once its sky has begun to change into another.
var _old_look: ChapterLook
var _tween: Tween


func _ready() -> void:
	_remember_light()
	_camera_size = camera.size


func _exit_tree() -> void:
	world.environment.ambient_light_energy = _ambient_energy


func wear(look: ChapterLook) -> void:
	world.environment = look.environment
	sun.light_color = look.sun_color
	sun.light_energy = look.sun_energy
	_remember_light()


## Changes the sky for good, step by step: 0 is what it was, 1 is the other one. The look of the chapter stays as it is.
func turn_sky(look: ChapterLook, share: float) -> void:
	if _old_look == null:
		_old_look = _put_look_away()
	var sky := world.environment
	for part in CHANGING_PARTS:
		sky.set(part, lerp(_old_look.environment.get(part), look.environment.get(part), share))
	sun.light_color = _old_look.sun_color.lerp(look.sun_color, share)
	_sun_energy = lerpf(_old_look.sun_energy, look.sun_energy, share)
	_ambient_energy = lerpf(
		_old_look.environment.ambient_light_energy, look.environment.ambient_light_energy, share)
	_light_up()


func dim() -> void:
	_change_to(DARK_SHARE, ZOOM_SHARE, DIM_SECONDS)


func restore() -> void:
	_change_to(1.0, 1.0, RESTORE_SECONDS)


func _remember_light() -> void:
	_sun_energy = sun.light_energy
	_ambient_energy = world.environment.ambient_light_energy


## From here on the stage works on a sky of its own.
func _put_look_away() -> ChapterLook:
	var look := ChapterLook.new()
	look.environment = world.environment
	look.environment.ambient_light_energy = _ambient_energy
	look.sun_color = sun.light_color
	look.sun_energy = _sun_energy
	world.environment = look.environment.duplicate()
	return look


func _light_up() -> void:
	sun.light_energy = _sun_energy * room_light * stage_light
	world.environment.ambient_light_energy = _ambient_energy * room_light * stage_light


func _change_to(light_share: float, zoom_share: float, seconds: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel().set_ignore_time_scale(true)
	_tween.tween_property(self, "stage_light", light_share, seconds)
	_tween.tween_property(camera, "size", _camera_size * zoom_share, seconds)
