class_name FirePatch
extends BurningGround
## A burning circle.

const RADIUS := 1.5

@onready var _warning: DangerMark = $Warning
@onready var _flames: CPUParticles3D = $Flames
@onready var _light: OmniLight3D = $Light


func _ready() -> void:
	_warning.cover_circle(RADIUS)
	_flames.emitting = false
	_light.hide()


func covers(place: Vector2) -> bool:
	return place.distance_to(Ground.to_plane(global_position)) <= RADIUS


func _show_warning(progress: float) -> void:
	_warning.progress = progress


func _ignite() -> void:
	_flames.emitting = true
	_light.show()
