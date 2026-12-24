class_name FirePatch
extends Threat
## A circle that warns, burns for a while and goes out.

const RADIUS := 1.5
const WARNING_SECONDS := 1.2
const BURNING_SECONDS := 2.0

var _seconds := 0.0

@onready var _warning: Node3D = $Warning
@onready var _flames: CPUParticles3D = $Flames
@onready var _light: OmniLight3D = $Light


func _ready() -> void:
	_flames.emitting = false
	_light.hide()


func _physics_process(delta: float) -> void:
	_seconds += delta
	if _seconds < WARNING_SECONDS:
		_warning.scale = Vector3.ONE * RADIUS * lerpf(0.3, 1.0, _seconds / WARNING_SECONDS)
		return
	_warning.scale = Vector3.ONE * RADIUS
	_flames.emitting = true
	_light.show()
	if _distance_to_prey() <= RADIUS:
		struck_prey.emit()
	if _seconds >= WARNING_SECONDS + BURNING_SECONDS:
		queue_free()
