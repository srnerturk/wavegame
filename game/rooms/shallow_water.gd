class_name ShallowWater
extends MeshInstance3D
## Water over the whole floor of a room. While it is there, every body has a reflection in it.

## Above the shade under a body, below every warning.
const HEIGHT := 0.035
const DRAIN_SECONDS := 2.6
const SHADER := preload("res://game/rooms/shallow_water.gdshader")
const MIRROR := preload("res://game/characters/water_mirror.gdshader")
## Both under the mist. The mirror lies under the water.
const PRIORITY := -5
const MIRROR_PRIORITY := -6

@export var size := Room.USUAL_SIZE

## From 1, when it covers the floor, to 0.
var level := 1.0:
	set(value):
		level = value
		_water.set_shader_parameter("level", value)
		_mirror.set_shader_parameter("level", value)

var _water := _material(SHADER, PRIORITY)
var _mirror := _material(MIRROR, MIRROR_PRIORITY)


func _enter_tree() -> void:
	ToonLook.mirror = _mirror


func _ready() -> void:
	position.y = HEIGHT
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var plane := PlaneMesh.new()
	plane.size = size
	plane.material = _water
	mesh = plane


func _exit_tree() -> void:
	# The next room may have brought its own by now.
	if ToonLook.mirror == _mirror:
		ToonLook.mirror = null


func drain() -> void:
	create_tween().tween_property(self, "level", 0.0, DRAIN_SECONDS)


static func _material(shader: Shader, priority: int) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	material.render_priority = priority
	return material
