class_name FlameJet
extends TimedHazard
## A nozzle that breathes fire along its local x axis.

@onready var _flames: CPUParticles3D = $Flames
@onready var _warning: DangerMark = $Warning
@onready var _light: OmniLight3D = $Light


func _show_phase(phase: HazardCycle.Phase) -> void:
	_mark(_warning, phase)
	_flames.emitting = phase == HazardCycle.Phase.OPEN
	_light.visible = phase == HazardCycle.Phase.OPEN
