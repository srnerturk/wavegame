class_name InkDrop
extends BurningGround
## A drop of ink that falls on a marked place.

const RADIUS := 1.4
const WARNING_SECONDS := 0.95
const SPLASH_SECONDS := 0.15
const INK := Color(0.03, 0.09, 0.09)

var _mark := DangerMark.new()


static func create(place: Vector3, p_prey: Node3D) -> InkDrop:
	var drop := InkDrop.new()
	drop.position = Vector3(place.x, 0.0, place.z)
	drop.prey = p_prey
	drop.warning_seconds = WARNING_SECONDS
	drop.burning_seconds = SPLASH_SECONDS
	return drop


func _ready() -> void:
	_mark.position.y = DangerMark.HEIGHT
	_mark.cover_circle(RADIUS)
	add_child(_mark)


func covers(place: Vector2) -> bool:
	return place.distance_to(Ground.to_plane(global_position)) <= RADIUS


func _show_warning(progress: float) -> void:
	_mark.progress = progress


func _ignite() -> void:
	for effect: Node3D in [
		BlastEffect.create(RADIUS, BlastEffect.DANGER_COLOR), ShatterEffect.create(Vector2.ZERO, INK)
	]:
		effect.position = global_position + Vector3.UP * 0.2
		add_sibling(effect)
