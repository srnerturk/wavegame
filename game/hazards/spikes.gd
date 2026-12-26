class_name Spikes
extends TimedHazard
## Blades hidden under a grate that glows before they come.

const HIDDEN_HEIGHT := -0.7
const MOVE_SECONDS := 0.08

@onready var _blades: Node3D = $Blades
@onready var _heat: Heat = $Heat


func _show_phase(phase: HazardCycle.Phase) -> void:
	_heat_up(_heat, phase)
	var height := 0.0 if phase == HazardCycle.Phase.OPEN else HIDDEN_HEIGHT
	create_tween().tween_property(_blades, "position:y", height, MOVE_SECONDS)
