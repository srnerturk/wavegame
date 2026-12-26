class_name RewardParade
extends Node
## Shows what was won one after another and everything else after that. One press shows it all.

## A prize has just appeared.
signal revealed(prize: Control)
signal finished

const COUNT_SECONDS := 0.7
const PRIZE_SECONDS := 0.35
## Time to look at a prize before the next one comes.
const PAUSE_SECONDS := 0.4
const REST_SECONDS := 0.3
const APPEAR_SECONDS := 0.12
const START_SCALE := 1.6
const FLARE := Color(2.4, 2.1, 1.6)


## A line of words leaps in. A medal is struck by light, and the pistol is put together before our eyes.
class Prize:
	extends RefCounted

	var place: Control
	var medal: Medal
	var is_pistol: bool

	func _init(p_place: Control, p_medal: Medal = null, p_is_pistol := false) -> void:
		place = p_place
		medal = p_medal
		is_pistol = p_is_pistol

	func seconds() -> float:
		return PistolForging.SECONDS if is_pistol else PRIZE_SECONDS + PAUSE_SECONDS


var is_playing := false

var _write_score: Callable
var _score := 0
var _prizes: Array[Prize] = []
var _rest: Array[Control] = []
var _effects: Array[Control] = []
var _showing: Tween
var _entrances: Array[Tween] = []


## The score is written by the caller, who knows its words.
func play(score: int, write_score: Callable, prizes: Array[Prize], rest: Array[Control]) -> void:
	_score = score
	_write_score = write_score
	_prizes = prizes
	_rest = rest
	_write_score.call(0)
	for hidden in _hidden():
		hidden.modulate.a = 0.0
	is_playing = true
	_showing = create_tween().set_ignore_time_scale(true)
	_showing.tween_method(_count, 0.0, 1.0, COUNT_SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	for prize in _prizes:
		_showing.tween_callback(_reveal.bind(prize))
		_showing.tween_interval(prize.seconds())
	_showing.tween_callback(_reveal_rest)
	_showing.tween_interval(REST_SECONDS)
	_showing.tween_callback(_end)


func skip() -> void:
	_showing.kill()
	for tween in _entrances:
		tween.kill()
	for effect in _effects:
		if is_instance_valid(effect):
			effect.queue_free()
	_write_score.call(_score)
	for hidden in _hidden():
		hidden.modulate = Color.WHITE
		hidden.scale = Vector2.ONE
	_end()


## Before any button hears of it.
func _input(event: InputEvent) -> void:
	if not is_playing or not LatePress.is_press(event):
		return
	get_viewport().set_input_as_handled()
	if SkipPrompt.leads_on(event) or event.is_action("ui_cancel"):
		skip()


func _count(share: float) -> void:
	_write_score.call(roundi(_score * share))


func _hidden() -> Array[Control]:
	var hidden := _rest.duplicate()
	hidden.append_array(_prizes.map(func(prize: Prize) -> Control: return prize.place))
	return hidden


func _reveal(prize: Prize) -> void:
	var entrance := _enter()
	if prize.medal:
		entrance.tween_property(prize.place, "modulate:a", 1.0, APPEAR_SECONDS)
		_strike(prize)
	else:
		prize.place.pivot_offset = prize.place.size / 2.0
		entrance.tween_property(prize.place, "scale", Vector2.ONE, PRIZE_SECONDS).from(
			Vector2.ONE * START_SCALE).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		entrance.parallel().tween_property(prize.place, "modulate", Color.WHITE, PRIZE_SECONDS).from(FLARE)
		_ring()
	revealed.emit(prize.place)


## It is heard when the light meets the medal.
func _strike(prize: Prize) -> void:
	if prize.is_pistol:
		var forging := PistolForging.over(prize.medal)
		forging.struck.connect(_ring)
		_effects.append(forging)
	else:
		var burst := RewardBurst.over(prize.medal)
		burst.struck.connect(_ring)
		_effects.append(burst)


func _ring() -> void:
	ScreenBoard.play(RunSounds.GOAL)


func _reveal_rest() -> void:
	for part in _rest:
		_enter().tween_property(part, "modulate:a", 1.0, REST_SECONDS)


func _enter() -> Tween:
	var entrance := create_tween().set_ignore_time_scale(true)
	_entrances.append(entrance)
	return entrance


func _end() -> void:
	is_playing = false
	finished.emit()
