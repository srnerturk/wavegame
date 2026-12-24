class_name GolemRising
extends Node3D
## What happens before the first fight with the golem: the gate falls shut, the candles go out,
## and the floor cracks open towards the place where it rises.

## From here on the golem may enter.
signal rising
signal over
signal heard(sound: StringName)

const LINE := preload("res://content/story/golem_line.tres")
const GATE := &"gate_slam"
const CANDLES := &"candles_out"
const CRACKS := &"floor_cracks"
const DARK_SECONDS := 3.0
const CRACK_SECONDS := 3.0
const ROAR_SECONDS := 3.5
const LEAVE_SECONDS := 0.8
const CANDLE_INTERVAL := 0.5
const GATE_SHAKE := 0.35
const CRACK_SHAKE := 0.12
const BAR_HEIGHT := 110.0
const BAR_SECONDS := 0.5

var _room: Room
var _camera_shake: CameraShake
var _special_stage: SpecialStage
var _has_risen := false
var _tween: Tween

## The camera follows it.
@onready var focus: Marker3D = $Focus

@onready var _cracks: MeshInstance3D = $Cracks
@onready var _top: ColorRect = %Top
@onready var _bottom: ColorRect = %Bottom
@onready var _subtitle: StorySubtitle = %Subtitle


## Call it before the scene enters the tree.
func prepare(room: Room, camera_shake: CameraShake, special_stage: SpecialStage) -> void:
	_room = room
	_camera_shake = camera_shake
	_special_stage = special_stage


func _ready() -> void:
	focus.position = _room.entrance()
	_move_bars(BAR_HEIGHT)
	_camera_shake.shake(GATE_SHAKE)
	heard.emit(GATE)
	var crack_material: ShaderMaterial = _cracks.material_override
	_tween = create_tween()
	_tween.tween_callback(heard.emit.bind(CANDLES)).set_delay(CANDLE_INTERVAL)
	for candle in _room.candles():
		_tween.tween_callback(candle.go_out)
		_tween.tween_interval(CANDLE_INTERVAL)
	_tween.tween_interval(DARK_SECONDS - CANDLE_INTERVAL * (_room.candles().size() + 1))
	_tween.tween_callback(_special_stage.dim)
	_tween.tween_callback(heard.emit.bind(CRACKS))
	_tween.tween_callback(_subtitle.say.bind(LINE))
	SpecialEffect.tween_parameter(_tween, crack_material, &"progress", 0.0, 1.0, CRACK_SECONDS)
	_tween.parallel().tween_property(
		focus, "position", Ground.to_world(EnemySpawner.BOSS_PLACE), CRACK_SECONDS * 0.8
	).set_trans(Tween.TRANS_SINE)
	for i in 6:
		_tween.parallel().tween_callback(
			_camera_shake.shake.bind(CRACK_SHAKE)).set_delay(CRACK_SECONDS * i / 6.0)
	_tween.tween_callback(_rise)
	_tween.tween_interval(ROAR_SECONDS)
	_tween.tween_callback(over.emit)


## Skipped or not, the golem is there afterwards and the room is lit for the fight.
func leave() -> void:
	_tween.kill()
	if not _has_risen:
		_rise()
	var farewell := create_tween()
	SpecialEffect.tween_parameter(
		farewell, _cracks.material_override, &"fade", 0.0, 1.0, LEAVE_SECONDS)
	farewell.tween_callback(queue_free)


func _rise() -> void:
	_has_risen = true
	_special_stage.restore()
	for candle in _room.candles():
		candle.light_up()
	_subtitle.clear()
	_move_bars(0.0)
	rising.emit()


func _move_bars(height: float) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_top, "offset_bottom", height, BAR_SECONDS)
	tween.tween_property(_bottom, "offset_top", -height, BAR_SECONDS)
