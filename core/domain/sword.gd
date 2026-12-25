class_name Sword
extends RefCounted
## A sword is the beam of its plain swing, its rhythm, its second move and its special attack.
## Some weapons shoot instead: their series is a drum of shots that has to be loaded again.

const USUAL_SERIES := 3

var beam: Beam:
	get:
		return _beam

var special: Beam:
	get:
		return _special

## Null for a weapon without one.
var second_move: SecondMove:
	get:
		return _second_move

var seconds_per_swing: float:
	get:
		return 1.0 / _swings_per_second

## How many blows lead to the finisher, that one included.
var series_length: int:
	get:
		return _series_length

## Zero for everything that never has to be loaded.
var reload_seconds: float:
	get:
		return _reload_seconds

var has_to_be_loaded: bool:
	get:
		return _reload_seconds > 0.0

var _beam: Beam
var _swings_per_second: float
var _special: Beam
var _second_move: SecondMove
var _series_length: int
var _reload_seconds: float


func _init(
	p_beam: Beam, p_swings_per_second: float, p_special: Beam, p_second_move: SecondMove = null,
	p_series_length := USUAL_SERIES, p_reload_seconds := 0.0
) -> void:
	_beam = p_beam
	_swings_per_second = p_swings_per_second
	_special = p_special
	_second_move = p_second_move
	_series_length = p_series_length
	_reload_seconds = p_reload_seconds
