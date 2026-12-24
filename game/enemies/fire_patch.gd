class_name FirePatch
extends Threat
## A circle that warns, burns for a while and goes out.

signal ignited

const RADIUS := 1.5
const WARNING_SECONDS := 1.2
const BURNING_SECONDS := 2.0

var _seconds := 0.0

@onready var _warning: DangerMark = $Warning
@onready var _flames: CPUParticles3D = $Flames
@onready var _light: OmniLight3D = $Light


func _ready() -> void:
	_warning.cover_circle(RADIUS)
	_flames.emitting = false
	_light.hide()


func _physics_process(delta: float) -> void:
	_seconds += delta
	if _seconds < WARNING_SECONDS:
		_warning.progress = _seconds / WARNING_SECONDS
		return
	_warning.progress = 1.0
	if not _flames.emitting:
		_flames.emitting = true
		_light.show()
		ignited.emit()
	if _distance_to_prey() <= RADIUS:
		struck_prey.emit()
	if _seconds >= WARNING_SECONDS + BURNING_SECONDS:
		queue_free()
