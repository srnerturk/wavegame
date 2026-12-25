class_name Pennant
extends MeshInstance3D
## A long narrow flag. It hangs limp, and stands straight out before the wind comes.

const LOOK := preload("res://game/hazards/pennant.gdshader")
const LENGTH := 1.7
const WIDTH := 0.42
const FOLDS := 14
const DROOP_SECONDS := 0.9

var pull: float:
	get:
		return _pull

var _pull := 0.0
var _tween: Tween
var _material := ShaderMaterial.new()


func _ready() -> void:
	_material.shader = LOOK
	var cloth := PlaneMesh.new()
	cloth.size = Vector2(LENGTH, WIDTH)
	cloth.subdivide_width = FOLDS
	cloth.orientation = PlaneMesh.FACE_Z
	cloth.center_offset = Vector3(LENGTH / 2.0, 0.0, 0.0)
	cloth.material = _material
	mesh = cloth
	# It swings far out of its own plane.
	extra_cull_margin = LENGTH
	_material.set_shader_parameter("cloth_length", LENGTH)
	_show_pull(0.0)


func tighten(seconds: float) -> void:
	_move_to(1.0, seconds)


func droop() -> void:
	_move_to(0.0, DROOP_SECONDS)


func _move_to(wanted: float, seconds: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_show_pull, _pull, wanted, seconds).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


func _show_pull(value: float) -> void:
	_pull = value
	_material.set_shader_parameter("pull", value)
