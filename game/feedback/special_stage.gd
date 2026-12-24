class_name SpecialStage
extends Node
## Sets the stage for a special attack: the lights go down and the camera leans in.
## Warnings glow on their own, so they stay visible in the dark.

const DARK_SHARE := 0.15
const ZOOM_SHARE := 0.75
const DIM_SECONDS := 0.2
const RESTORE_SECONDS := 0.35

@export var sun: DirectionalLight3D
@export var world: WorldEnvironment
@export var camera: Camera3D

var _sun_energy: float
var _ambient_energy: float
var _camera_size: float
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


func dim() -> void:
	_change_to(DARK_SHARE, ZOOM_SHARE, DIM_SECONDS)


func restore() -> void:
	_change_to(1.0, 1.0, RESTORE_SECONDS)


func _remember_light() -> void:
	_sun_energy = sun.light_energy
	_ambient_energy = world.environment.ambient_light_energy


func _change_to(light_share: float, zoom_share: float, seconds: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel().set_ignore_time_scale(true)
	_tween.tween_property(sun, "light_energy", _sun_energy * light_share, seconds)
	_tween.tween_property(
		world.environment, "ambient_light_energy", _ambient_energy * light_share, seconds
	)
	_tween.tween_property(camera, "size", _camera_size * zoom_share, seconds)
