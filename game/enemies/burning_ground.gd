@abstract
class_name BurningGround
extends Threat
## Ground that warns, burns for a while and goes out.

signal ignited

@export var warning_seconds := 1.2
@export var burning_seconds := 2.0

var _seconds := 0.0
var _is_burning := false


func _physics_process(delta: float) -> void:
	_seconds += delta
	_show_warning(minf(1.0, _seconds / warning_seconds))
	if _seconds < warning_seconds:
		return
	if not _is_burning:
		_is_burning = true
		_ignite()
		ignited.emit()
	if covers(Ground.to_plane(prey.global_position)):
		struck_prey.emit()
	if _seconds >= warning_seconds + burning_seconds:
		queue_free()


func is_about_to_strike(seconds: float) -> bool:
	return (
		not _is_burning
		and _seconds < warning_seconds and _seconds + seconds >= warning_seconds
		and covers(Ground.to_plane(prey.global_position))
	)


## Whether this place on the ground plane burns, or is about to.
@abstract func covers(place: Vector2) -> bool


@abstract func _show_warning(progress: float) -> void


@abstract func _ignite() -> void
