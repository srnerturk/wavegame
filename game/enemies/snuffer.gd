class_name Snuffer
extends Enemy
## A shadow that harms nobody. It runs from candle to candle and puts them out.

signal candle_snuffed(stand: VotiveCandles)

const REACH := 1.1
const SNUFF_SECONDS := 1.0
const SHADOW := Color(0.02, 0.03, 0.05, 0.85)

## The candles it knows.
var stands: Array[VotiveCandles] = []

var _target: VotiveCandles
var _snuffing_seconds := 0.0


func _ready() -> void:
	super()
	_clear_tint()


func _act(delta: float) -> void:
	if _target == null or not _target.is_lit:
		_target = _nearest_flame()
		_snuffing_seconds = 0.0
	if _target == null:
		return
	if Ground.to_plane(_goal() - global_position).length() > REACH:
		_approach(delta)
		return
	if _snuffing_seconds == 0.0:
		_start_attack()
	_snuffing_seconds += delta
	if _snuffing_seconds >= SNUFF_SECONDS:
		_snuffing_seconds = 0.0
		candle_snuffed.emit(_target)


func _goal() -> Vector3:
	return _target.global_position if _target else super()


## Under every other colour it stays a shadow.
func _clear_tint() -> void:
	_set_tint(SHADOW)


func _nearest_flame() -> VotiveCandles:
	var nearest: VotiveCandles = null
	for stand in stands:
		if stand.is_lit and (nearest == null or _distance_to(stand) < _distance_to(nearest)):
			nearest = stand
	return nearest


func _distance_to(stand: VotiveCandles) -> float:
	return global_position.distance_to(stand.global_position)
