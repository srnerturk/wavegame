class_name EliteCrown
extends Node3D
## The crown that turns above an elite's head. Its owner is worth hunting.

const MODEL := preload("res://content/models/crown.glb")
const TURNS_PER_SECOND := 0.35
const FLOAT_HEIGHT := 0.05
const FLOATS_PER_SECOND := 0.8
const LIGHT_RANGE := 2.2

var _seconds := 0.0
var _model: Node3D = MODEL.instantiate()


func _ready() -> void:
	ToonLook.dress(_model)
	add_child(_model)
	var light := OmniLight3D.new()
	light.light_color = SpecialEffect.GOLD
	light.light_energy = 0.8
	light.omni_range = LIGHT_RANGE
	add_child(light)


func _process(delta: float) -> void:
	_seconds += delta
	_model.rotation.y = _seconds * TAU * TURNS_PER_SECOND
	_model.position.y = sin(_seconds * TAU * FLOATS_PER_SECOND) * FLOAT_HEIGHT
