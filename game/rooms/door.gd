class_name Door
extends Area3D
## The way out. When the room is cleared its gate sinks and light falls through.

signal entered

const OPEN_SECONDS := 0.4
const SUNK_HEIGHT := -2.8

@export var open_color := Color(0.75, 1.0, 1.0)

var _is_open := false

@onready var _gate: Node3D = $Gate
@onready var _passage: Node3D = $Passage
@onready var _light: OmniLight3D = $Light


func _ready() -> void:
	_light.light_energy = 0.0


func _physics_process(_delta: float) -> void:
	if _is_open and has_overlapping_bodies():
		_is_open = false
		entered.emit()


func open() -> void:
	_is_open = true
	show()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = open_color
	material.emission_enabled = true
	material.emission = open_color
	for mesh: MeshInstance3D in _passage.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = material
	_passage.show()
	var tween := create_tween().set_parallel()
	tween.tween_property(_gate, "position:y", SUNK_HEIGHT, OPEN_SECONDS)
	tween.tween_property(_light, "light_energy", 5.0, OPEN_SECONDS)
