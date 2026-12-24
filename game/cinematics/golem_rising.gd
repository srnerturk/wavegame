class_name GolemRising
extends BossEntrance
## The gate falls shut, the candles go out, and the floor cracks open towards the golem.

const LINE := preload("res://content/story/golem_line.tres")
const GATE := &"gate_slam"
const CANDLES := &"candles_out"
const CRACKS := &"floor_cracks"
const DARK_SECONDS := 3.0
const CRACK_SECONDS := 3.0
const CANDLE_INTERVAL := 0.5


func _lead_up(tween: Tween) -> void:
	heard.emit(GATE)
	tween.tween_callback(heard.emit.bind(CANDLES)).set_delay(CANDLE_INTERVAL)
	for candle in _room.candles():
		tween.tween_callback(candle.go_out)
		tween.tween_interval(CANDLE_INTERVAL)
	tween.tween_interval(DARK_SECONDS - CANDLE_INTERVAL * (_room.candles().size() + 1))
	_cross_floor(tween, CRACKS, LINE, CRACK_SECONDS)
