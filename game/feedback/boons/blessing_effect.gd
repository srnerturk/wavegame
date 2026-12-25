class_name BlessingEffect
extends BoonEffect
## The candle maker gives a boon away: braided light leaves his candle and runs into the knight's blade.

const THREADS := 3
const RUN_SECONDS := 1.0
const SECONDS := 1.7
const RISE := 1.3
const ASIDE := 0.7
const SCATTER_RADIUS := 0.9

var _candle: Vector3
var _bearer: Player
var _element: Boon.Element
var _threads: Array[LightThread] = []


func _init(candle: Vector3, bearer: Player, element: Boon.Element) -> void:
	_candle = candle
	_bearer = bearer
	_element = element


func _ready() -> void:
	global_position = _candle
	var hand := WeaponHand.place_of(_bearer)
	for i in THREADS:
		# The last one already has the colour of the gift.
		var color := COLORS[_element] if i == THREADS - 1 else SpecialEffect.GOLD
		var thread := LightThread.create(_candle, hand, color, TAU * i / THREADS, RISE, ASIDE)
		add_child(thread)
		thread.run(create_tween(), RUN_SECONDS)
		_threads.append(thread)
	_add_star(SpecialEffect.GOLD, 2.0, Vector3.ZERO, 0.4)
	create_tween().tween_callback(_arrive).set_delay(RUN_SECONDS * 0.6)
	_end_after(SECONDS)


func _process(_delta: float) -> void:
	var hand := WeaponHand.place_of(_bearer)
	for thread in _threads:
		thread.goal = hand


func _arrive() -> void:
	var color := COLORS[_element]
	global_position = _bearer.global_position
	_add_star(color, 2.2, WeaponHand.place_of(_bearer) - global_position, 0.45)
	_flash_light(color, 4.0)
	add_child(LightDust.create_around(SCATTER_RADIUS, color))
	if _element == Boon.Element.NONE:
		var ring := BlastEffect.create(SCATTER_RADIUS * 1.4, color)
		ring.position.y = SpellEffect.FLOOR_HEIGHT
		add_child(ring)
	else:
		add_child(BoonEffect.touch(_element, true))
