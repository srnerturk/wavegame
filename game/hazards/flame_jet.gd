class_name FlameJet
extends TimedHazard
## A nozzle that breathes fire along its local x axis.

@onready var _flames: CPUParticles3D = $Flames
@onready var _warning: Node3D = $Warning
@onready var _light: OmniLight3D = $Light


func _show_phase(phase: HazardCycle.Phase) -> void:
	_warning.visible = phase != HazardCycle.Phase.CLOSED
	_flames.emitting = phase == HazardCycle.Phase.OPEN
	_light.visible = phase == HazardCycle.Phase.OPEN
