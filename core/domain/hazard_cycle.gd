class_name HazardCycle
extends RefCounted
## The rhythm of a trap: closed, warning, open. It strikes each target once per opening.

enum Phase { CLOSED, WARNING, OPEN }

## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001

var phase: Phase:
	get:
		return _phase

var _seconds: Dictionary[Phase, float]
var _phase := Phase.CLOSED
var _phase_seconds := 0.0
var _struck: Dictionary[int, bool] = {}


func _init(warning_seconds: float, open_seconds: float, closed_seconds: float) -> void:
	_seconds = {
		Phase.CLOSED: closed_seconds, Phase.WARNING: warning_seconds, Phase.OPEN: open_seconds
	}


func tick(delta: float) -> void:
	_phase_seconds += delta
	while _phase_seconds >= _seconds[_phase] - TIME_TOLERANCE:
		_phase_seconds -= _seconds[_phase]
		_phase = ((_phase + 1) % Phase.size()) as Phase
		_struck.clear()


func try_strike(target_id: int) -> bool:
	if _phase != Phase.OPEN or _struck.has(target_id):
		return false
	_struck[target_id] = true
	return true
