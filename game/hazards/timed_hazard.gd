@abstract
class_name TimedHazard
extends Hazard
## A hazard that warns, opens and closes in a steady rhythm.

signal phase_changed(phase: HazardCycle.Phase)

@export var warning_seconds := 0.7
@export var open_seconds := 1.0
@export var closed_seconds := 2.0
## Lets neighbouring hazards take turns.
@export var head_start_seconds := 0.0

var phase: HazardCycle.Phase:
	get:
		return _cycle.phase

var _cycle: HazardCycle


func _ready() -> void:
	_cycle = HazardCycle.new(warning_seconds, open_seconds, closed_seconds)
	_cycle.tick(head_start_seconds)
	_show_phase(_cycle.phase)


func _physics_process(delta: float) -> void:
	if _is_shut_down:
		return
	var previous := _cycle.phase
	_cycle.tick(delta)
	if _cycle.phase != previous:
		_show_phase(_cycle.phase)
		phase_changed.emit(_cycle.phase)
	if _cycle.phase == HazardCycle.Phase.OPEN:
		_strike_overlapping(_cycle.try_strike)


@abstract func _show_phase(phase: HazardCycle.Phase) -> void


func _mark(warning: DangerMark, phase: HazardCycle.Phase) -> void:
	warning.visible = phase != HazardCycle.Phase.CLOSED
	if phase == HazardCycle.Phase.WARNING:
		warning.fill(warning_seconds)
	else:
		warning.fill_up()


func _heat_up(heat: Heat, phase: HazardCycle.Phase) -> void:
	match phase:
		HazardCycle.Phase.WARNING:
			heat.rise(warning_seconds)
		HazardCycle.Phase.OPEN:
			heat.stay()
		HazardCycle.Phase.CLOSED:
			heat.cool()


func _show_harmless() -> void:
	_show_phase(HazardCycle.Phase.CLOSED)
