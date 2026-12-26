class_name SwallowedLight
extends RefCounted
## The light of a room inside the one who drank it. It protects him, and every candle that burns again
## takes its share back. Once all of them burn it bursts out of him.

enum State { DRAWING, HELD, OPEN, OVER }

const DRAWING_SECONDS := 3.0
const HELD_SECONDS := 20.0
const OPEN_SECONDS := 5.0
## Absorbs floating point drift when frame times are summed.
const TIME_TOLERANCE := 0.0001
const NOWHERE := Vector2.INF

var state: State:
	get:
		return _state

## Whether nothing can harm him now.
var protects: bool:
	get:
		return _state in [State.DRAWING, State.HELD]

## How much of the light he holds, from 0 to 1.
var share: float:
	get:
		return float(_candles.count_dark()) / _candles.count() if _state == State.HELD else 0.0

## Where a candle stands that is none. Whoever strikes it loses a flame. NOWHERE without one.
var trap := NOWHERE

var _candles: DarkCandles
var _state := State.DRAWING
var _seconds := 0.0
## Struck while he drank.
var _saved: Array[int] = []


func _init(candles: DarkCandles) -> void:
	_candles = candles
	_candles.light_all()


func strike(swing: Swing) -> void:
	if _state == State.DRAWING:
		_saved.append_array(_candles.touched_by(swing))
	_candles.light(swing)
	if trap != NOWHERE and not swing.beams_covering(trap, DarkCandles.RADIUS).is_empty():
		trap = NOWHERE
		_candles.lose_one()


func tick(delta: float) -> void:
	_seconds += delta
	match _state:
		State.DRAWING:
			if _has_passed(DRAWING_SECONDS):
				for index in _candles.count():
					if index not in _saved:
						_candles.go_out(index)
				_enter(State.HELD)
				_open_if_empty()
		State.HELD:
			_open_if_empty()
			if _state == State.HELD and _has_passed(HELD_SECONDS):
				_candles.light_all()
				_enter(State.OVER)
		State.OPEN:
			if _has_passed(OPEN_SECONDS):
				_enter(State.OVER)


func _open_if_empty() -> void:
	if _candles.count_dark() == 0:
		_enter(State.OPEN)


func _has_passed(seconds: float) -> bool:
	return _seconds >= seconds - TIME_TOLERANCE


func _enter(state_now: State) -> void:
	_state = state_now
	trap = NOWHERE
	_seconds = 0.0
