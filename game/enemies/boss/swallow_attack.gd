class_name SwallowAttack
extends BossAttack
## He rises in the middle of the room and drinks its light. Every time there is one more trick.

const SWALLOW := &"swallow"
const BURST := &"burst"
const RISE := &"rise"
const RISE_SECONDS := 1.0
const TIMES_WITH_SNUFFERS := 2
const TIMES_WITH_FALSE_CANDLE := 3
const SECONDS_BETWEEN_DROPS := 3.2

var _times := 0
var _state := SwallowedLight.State.DRAWING
var _drop_seconds := 0.0
var _rising_seconds := 0.0


func cancel() -> void:
	(_boss as ShadowSage).rest_in(ShadowSage.IDLE)


func _begin() -> void:
	_times += 1
	_state = SwallowedLight.State.DRAWING
	_drop_seconds = 0.0
	_rising_seconds = 0.0
	var sage := _boss as ShadowSage
	sage.rise_at(Vector3(0.0, sage.global_position.y, 0.0))
	sage.rest_in(SWALLOW)
	sage.light_drawn.emit()


func _proceed(delta: float) -> bool:
	var sage := _boss as ShadowSage
	if sage.light == null:
		return false
	if sage.light.state != _state:
		_state = sage.light.state
		_follow(sage)
	match _state:
		SwallowedLight.State.HELD:
			_drop_seconds += delta
			if _drop_seconds >= SECONDS_BETWEEN_DROPS:
				_drop_seconds = 0.0
				sage.threat_released.emit(InkDrop.create(sage.prey.global_position, sage.prey))
		SwallowedLight.State.OVER:
			_rising_seconds += delta
	return _rising_seconds >= RISE_SECONDS


func _follow(sage: ShadowSage) -> void:
	match _state:
		SwallowedLight.State.HELD:
			if _times >= TIMES_WITH_SNUFFERS:
				sage.snuffers_called.emit()
			if _times >= TIMES_WITH_FALSE_CANDLE:
				sage.false_candle_set.emit()
		SwallowedLight.State.OPEN:
			sage.rest_in(ShadowSage.STUNNED)
			sage.perform(BURST)
			sage.light_burst.emit()
		SwallowedLight.State.OVER:
			sage.rest_in(ShadowSage.IDLE)
			sage.perform(RISE)
