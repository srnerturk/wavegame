class_name Spikes
extends TimedHazard
## Blades hidden in the floor.

const HIDDEN_HEIGHT := -0.7
const MOVE_SECONDS := 0.08

@onready var _blades: Node3D = $Blades
@onready var _warning: Node3D = $Warning


func _show_phase(phase: HazardCycle.Phase) -> void:
	_warning.visible = phase != HazardCycle.Phase.CLOSED
	var height := 0.0 if phase == HazardCycle.Phase.OPEN else HIDDEN_HEIGHT
	create_tween().tween_property(_blades, "position:y", height, MOVE_SECONDS)
