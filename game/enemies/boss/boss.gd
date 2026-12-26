@abstract
class_name Boss
extends Enemy
## It walks up to its prey and picks one attack after another; every new stage adds more.
## What it can do lies in its BossAttack children.

## Worse than being struck.
signal prey_crushed
signal ground_shaken(place: Vector3, radius: float)
signal wall_struck(place: Vector3)
signal guards_called
signal roared
## The warning has just appeared, and the blow is on its way.
signal blow_prepared(blow: StringName)
## The very moment a blow comes down, whether it strikes or not.
signal blow_fell(blow: StringName)
## A new stage or its end cut the attack short.
signal attack_broken_off

const ROAR := &"roar"
const DEATH := &"death"
## Loops of those who have something to say, on their feet and after they gave up. Not every body has them.
const TALK := &"talk"
const SIT_TALK := &"sit_talk"
const NEAREST_DISTANCE := 1.8
const MOST_AIM_ERROR := deg_to_rad(20.0)
const CHILLED_PACE := 0.85
const LAST_STAGE := 3
const WALL_LAYER := 1

## By stage.
@export var paces: Array[float] = [1.0, 1.0, 1.0]
@export var rest_seconds: Array[float] = [1.0, 1.0, 1.0]
@export_group("End")
## Breaks out of it when it falls.
@export var light_color := Color.WHITE
@export var chip_color := Color.BLACK
## Sits down and stays, instead of bursting.
@export var gives_up := false

var stage := 1

var _attacks: Array[BossAttack] = []
var _attack: BossAttack
var _last_attack: BossAttack
var _roar_seconds := 0.0
var _rest_left := 0.0


func _ready() -> void:
	super()
	_attacks.assign(find_children("*", "BossAttack", false, false))
	# It rises roaring, and the rules let nobody harm it for just as long.
	_roar(BossStages.CHANGE_SECONDS - EMERGE_SECONDS)


func enter_stage(new_stage: int) -> void:
	if new_stage <= stage:
		return
	stage = new_stage
	_drop_attack()
	_change_stage()


## Stands where it is and lets the time pass before it fights.
func stay(seconds: float) -> void:
	_roar_seconds = seconds


## Too mighty to be pushed.
func knock_back(_direction: Vector2, _distance := KNOCKBACK_DISTANCE, _weight := 1.0) -> void:
	_body.flash()


func pull_towards(_center: Vector2, _nearest_distance: float, _step: float) -> void:
	pass


func throw_back(_direction: Vector2) -> void:
	pass


func reel_in(_center: Vector2) -> void:
	pass


func blow_along(_step: Vector2) -> void:
	pass


func perform(action: StringName) -> void:
	_body.play(action)


## For blows with its own body.
func threaten(share: float) -> void:
	_threaten(share)


func calm_down() -> void:
	_calm_down()


func offset_to_prey() -> Vector2:
	return _offset_to_prey()


func distance_to_wall(direction: Vector2, farthest: float) -> float:
	var from := global_position + Vector3.UP * EYE_HEIGHT
	var query := PhysicsRayQueryParameters3D.create(
		from, from + Ground.to_world(direction * farthest), WALL_LAYER
	)
	var wall := get_world_3d().direct_space_state.intersect_ray(query)
	return farthest if wall.is_empty() else from.distance_to(wall.position)


## Harmless from now on. The body plays its end where it stands.
func fall() -> void:
	set_physics_process(false)
	_drop_attack()
	_body.move(Vector2.ZERO)
	if not gives_up:
		perform(DEATH)
	elif _body.knows(SIT_TALK):
		_body.rest_in(SIT_TALK)
		perform(DEATH)
	else:
		_body.play_last(DEATH)


## Before the fight.
func talk(is_talking: bool) -> void:
	if _body.knows(TALK):
		_body.rest_in(TALK if is_talking else CharacterModel.IDLE)


func _change_stage() -> void:
	_roar(BossStages.CHANGE_SECONDS)


func _act(delta: float) -> void:
	for attack in _attacks:
		attack.cool_down(delta)
	if _roar_seconds > 0.0:
		_roar_seconds -= delta
	elif _attack:
		_continue_attack(delta)
	else:
		_rest_left -= delta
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
		_rest_left = rest_seconds[stage - 1]


func _close_in(delta: float) -> void:
	if _offset_to_prey().length() > NEAREST_DISTANCE:
		_approach(delta)
	else:
		_turn_towards(_offset_to_prey(), delta)


## Repeats itself only when there is nothing else to do.
func _pick_attack() -> BossAttack:
	if _rest_left > 0.0 or absf(facing.angle_to(_offset_to_prey())) > MOST_AIM_ERROR:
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
		attack_broken_off.emit()


func _roar(seconds: float) -> void:
	_roar_seconds = seconds
	perform(ROAR)
	roared.emit()


func _pace() -> float:
	return paces[stage - 1] * (CHILLED_PACE if _slow_seconds > 0.0 else 1.0)
