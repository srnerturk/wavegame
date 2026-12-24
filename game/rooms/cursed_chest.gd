class_name CursedChest
extends Area3D
## A gift with a price. It opens for whoever stands beside it long enough to mean it.

signal opened

const REACH := 1.6
const HOLD_SECONDS := 1.0
const LID_SECONDS := 0.5
const OPEN_ANGLE := deg_to_rad(-110.0)
const LIGHT_ENERGY := 5.0

var _is_open := false

@onready var _lid: Node3D = $Lid
@onready var _seal: FloorSeal = $Seal
@onready var _light: OmniLight3D = $Light
@onready var _sign: Label3D = $Sign


func _ready() -> void:
	_seal.cover_circle(REACH)


func _physics_process(delta: float) -> void:
	if _is_open:
		return
	_seal.progress += (delta if has_overlapping_bodies() else -delta) / HOLD_SECONDS
	if is_equal_approx(_seal.progress, 1.0):
		_open()


func _open() -> void:
	_is_open = true
	_sign.hide()
	var tween := create_tween().set_parallel()
	tween.tween_property(_lid, "rotation:x", OPEN_ANGLE, LID_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_light, "light_energy", LIGHT_ENERGY, LID_SECONDS)
	opened.emit()
