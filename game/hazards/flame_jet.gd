class_name FlameJet
extends TimedHazard
## A stone beast that breathes fire along its local x axis. Its mouth glows before.

@onready var _flames: CPUParticles3D = $Flames
@onready var _heat: Heat = $Heat
@onready var _light: OmniLight3D = $Light


func _show_phase(phase: HazardCycle.Phase) -> void:
	_heat_up(_heat, phase)
	_flames.emitting = phase == HazardCycle.Phase.OPEN
	_light.visible = phase == HazardCycle.Phase.OPEN
