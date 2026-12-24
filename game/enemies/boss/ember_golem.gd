class_name EmberGolem
extends Enemy
## The boss. It walks up to its prey and picks one attack after another; every new stage adds more.
## What it can do lies in its BossAttack children.

## Worse than being struck.
signal prey_crushed
signal ground_shaken(place: Vector3, radius: float)
signal wall_struck(place: Vector3)
signal guards_called
signal roared

const ROAR := &"roar"
const DEATH := &"death"
const NEAREST_DISTANCE := 1.8
const MOST_AIM_ERROR := deg_to_rad(20.0)
const CHILLED_PACE := 0.85
## By stage.
const PACES: Array[float] = [1.0, 1.1, 1.4]
const REST_SECONDS: Array[float] = [1.1, 0.8, 0.5]
const LAST_STAGE := 3

var stage := 1

var _attacks: Array[BossAttack] = []
var _attack: BossAttack
var _last_attack: BossAttack
var _roar_seconds := 0.0
var _rest_seconds := 0.0

@onready var _fire_bar: GolemFireBar = $FireBar


func _ready() -> void:
	super()
	_attacks.assign(find_children("*", "BossAttack", false, false))
	_fire_bar.prey = prey
	_fire_bar.struck_prey.connect(struck_prey.emit)
	# It rises roaring, and the rules let nobody harm it for just as long.
	_roar(BossStages.CHANGE_SECONDS - EMERGE_SECONDS)


func enter_stage(new_stage: int) -> void:
	if new_stage <= stage:
		return
	stage = new_stage
	_drop_attack()
	_roar(BossStages.CHANGE_SECONDS)
	if stage == LAST_STAGE:
		_fire_bar.light_up()


## Stands where it is and lets the time pass before it fights.
func stay(seconds: float) -> void:
	_roar_seconds = seconds


## Too heavy to be pushed.
func knock_back(_direction: Vector2) -> void:
	_body.flash()


func pull_towards(_center: Vector2, _nearest_distance: float, _step: float) -> void:
	pass


func perform(action: StringName) -> void:
	_body.play(action)


func offset_to_prey() -> Vector2:
	return _offset_to_prey()


## Harmless from now on. The body plays its end where it stands.
func fall() -> void:
	set_physics_process(false)
	_drop_attack()
	_fire_bar.put_out()
	_body.move(Vector2.ZERO)
	perform(DEATH)


func _act(delta: float) -> void:
	for attack in _attacks:
		attack.cool_down(delta)
	if _roar_seconds > 0.0:
		_roar_seconds -= delta
	elif _attack:
		_continue_attack(delta)
	else:
		_rest_seconds -= delta
		_attack = _pick_attack()
		if _attack:
			_attack.start()
			attack_started.emit()
		else:
			_close_in(delta)


func _strikes_within(seconds: float) -> bool:
	return _attack != null and _attack.strikes_within(seconds)


func _continue_attack(delta: float) -> void:
	if _attack.advance(delta):
		_last_attack = _attack
		_attack = null
		_rest_seconds = REST_SECONDS[stage - 1]


func _close_in(delta: float) -> void:
	if _offset_to_prey().length() > NEAREST_DISTANCE:
		_approach(delta)
	else:
		_turn_towards(_offset_to_prey(), delta)


## Repeats itself only when there is nothing else to do.
func _pick_attack() -> BossAttack:
	if _rest_seconds > 0.0 or absf(facing.angle_to(_offset_to_prey())) > MOST_AIM_ERROR:
		return null
	var ready_ones := _attacks.filter(func(attack: BossAttack) -> bool: return attack.is_ready())
	var others := ready_ones.filter(func(attack: BossAttack) -> bool: return attack != _last_attack)
	if ready_ones.is_empty():
		return null
	return (ready_ones if others.is_empty() else others).pick_random()


func _drop_attack() -> void:
	if _attack:
		_attack.cancel()
		_attack = null


func _roar(seconds: float) -> void:
	_roar_seconds = seconds
	perform(ROAR)
	roared.emit()


func _pace() -> float:
	return PACES[stage - 1] * (CHILLED_PACE if _slow_seconds > 0.0 else 1.0)
