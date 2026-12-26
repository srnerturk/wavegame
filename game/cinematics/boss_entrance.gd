@abstract
class_name BossEntrance
extends Node3D
## What happens before the first fight with a boss: the way back closes, something runs over the
## floor towards the place of the boss, and there it rises.

## From here on the boss may enter.
signal rising
signal over
signal heard(sound: StringName)

const ROAR_SECONDS := 3.5
const LEAVE_SECONDS := 0.8
const GATE_SHAKE := 0.35
const FLOOR_SHAKE := 0.12
const FLOOR_SHAKES := 6
const BAR_HEIGHT := 110.0
const BAR_SECONDS := 0.5

@export var roar_seconds := ROAR_SECONDS

var has_risen := false

var _room: Room
var _camera_shake: CameraShake
var _special_stage: SpecialStage
var _tween: Tween

## The camera follows it.
@onready var focus: Marker3D = $Focus

@onready var _floor: MeshInstance3D = $Floor
@onready var _top: ColorRect = %Top
@onready var _bottom: ColorRect = %Bottom


## Call it before the scene enters the tree.
func prepare(room: Room, camera_shake: CameraShake, special_stage: SpecialStage) -> void:
	_room = room
	_camera_shake = camera_shake
	_special_stage = special_stage


func _ready() -> void:
	focus.position = _room.entrance()
	_move_bars(BAR_HEIGHT)
	_camera_shake.shake(GATE_SHAKE)
	_tween = create_tween()
	_lead_up(_tween)
	_tween.tween_callback(_rise_and_roar)


## It rises at once, or it has roared enough.
func advance() -> void:
	_tween.kill()
	if has_risen:
		over.emit()
	else:
		_rise_and_roar()


## Skipped or not, the boss is there afterwards and the room is lit for the fight.
func leave() -> void:
	_tween.kill()
	if not has_risen:
		_rise()
	var farewell := create_tween()
	SpecialEffect.tween_parameter(
		farewell, _floor.material_override, &"fade", 0.0, 1.0, LEAVE_SECONDS)
	farewell.tween_callback(queue_free)


## Everything until the boss rises.
@abstract func _lead_up(tween: Tween) -> void


## It grows dark, and the camera follows what runs over the floor.
func _cross_floor(tween: Tween, sound: StringName, seconds: float) -> void:
	tween.tween_callback(_special_stage.dim)
	tween.tween_callback(heard.emit.bind(sound))
	SpecialEffect.tween_parameter(
		tween, _floor.material_override, &"progress", 0.0, 1.0, seconds)
	tween.parallel().tween_property(
		focus, "position", Ground.to_world(EnemySpawner.BOSS_PLACE), seconds * 0.8
	).set_trans(Tween.TRANS_SINE)
	for i in FLOOR_SHAKES:
		tween.parallel().tween_callback(
			_camera_shake.shake.bind(FLOOR_SHAKE)).set_delay(seconds * i / FLOOR_SHAKES)


func _rise_and_roar() -> void:
	_rise()
	_tween = create_tween()
	_tween.tween_interval(roar_seconds)
	_tween.tween_callback(over.emit)


func _rise() -> void:
	has_risen = true
	_special_stage.restore()
	for candle in _room.candles():
		candle.light_up()
	_move_bars(0.0)
	rising.emit()


func _move_bars(height: float) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_top, "offset_bottom", height, BAR_SECONDS)
	tween.tween_property(_bottom, "offset_top", -height, BAR_SECONDS)
