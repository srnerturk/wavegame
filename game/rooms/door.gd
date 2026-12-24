class_name Door
extends Area3D
## The way out. Lights up when the room is cleared.

signal entered

const OPEN_SECONDS := 0.3

@export var open_color := Color(0.75, 1.0, 1.0)

var _is_open := false

@onready var _panel: MeshInstance3D = $Panel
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
	_panel.material_override = material
	create_tween().tween_property(_light, "light_energy", 5.0, OPEN_SECONDS)
