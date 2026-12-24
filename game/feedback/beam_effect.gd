class_name BeamEffect
extends Node3D
## Shows a beam exactly where it hits: the mesh is built from the same Beam the rules use.

const SHADER := preload("res://game/feedback/beam.gdshader")
const CORE_COLORS: Array[Color] = [
	Color(0.15, 0.9, 1.0), Color(0.15, 0.4, 1.0), Color(0.65, 0.2, 1.0), Color(0.9, 0.95, 1.0)
]
const RIM_COLORS: Array[Color] = [
	Color(0.6, 1.0, 1.0), Color(0.5, 0.75, 1.0), Color(0.9, 0.6, 1.0), Color(1.0, 0.85, 0.35)
]
const HEIGHT := 0.6
const TRAIL_HEIGHT := 0.03
const SWEEP_SECONDS := 0.06
const FADE_SECONDS := 0.14
const TRAIL_SECONDS := 0.5
const FINISHER_STRENGTH := 1.7
const TRAIL_STRENGTH := 0.5
const SPECIAL_STRENGTH := 2.4
const SPECIAL_FADE_SECONDS := 0.45
const LONGEST_LIGHT_RANGE := 14.0
const MAX_LIGHTS := 8
const LIGHT_GROUP := "beam_lights"

var _beam: Beam
var _direction: Vector2
var _tier: int
var _sweep_sign: float
var _delay: float
var _is_special := false


## The delay lets a reflected beam follow the one that hit the wall.
static func create(
	placed: PlacedBeam, tier: int, sweep_sign: float, delay: float = 0.0
) -> BeamEffect:
	var effect := BeamEffect.new()
	effect._beam = placed.beam
	effect._direction = placed.direction
	effect._tier = tier
	effect._sweep_sign = sweep_sign
	effect._delay = delay
	return effect


func as_special() -> BeamEffect:
	_is_special = true
	return self


func _ready() -> void:
	var mesh := BeamMesh.build(_beam, _direction, _sweep_sign)
	var leaves_trail := _beam.is_finisher or _is_special
	var strength := 1.0
	if _is_special:
		strength = SPECIAL_STRENGTH
	elif _beam.is_finisher:
		strength = FINISHER_STRENGTH
	var fade := SPECIAL_FADE_SECONDS if _is_special else FADE_SECONDS
	_play(_add_layer(mesh, HEIGHT, strength), fade)
	if leaves_trail:
		_play(_add_layer(mesh, TRAIL_HEIGHT, TRAIL_STRENGTH), TRAIL_SECONDS)
	_flash_light(strength)
	if _beam is BurstBeam:
		_open_outwards()
	var afterglow := TRAIL_SECONDS if leaves_trail else fade
	create_tween().tween_callback(queue_free).set_delay(_delay + SWEEP_SECONDS + afterglow)


func _open_outwards() -> void:
	scale = Vector3(0.3, 1.0, 0.3)
	create_tween().tween_property(self, "scale", Vector3.ONE, SWEEP_SECONDS)


static func core_color(tier: int) -> Color:
	return CORE_COLORS[tier]


static func rim_color(tier: int) -> Color:
	return RIM_COLORS[tier]


func _add_layer(mesh: Mesh, height: float, strength: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("core_color", core_color(_tier))
	material.set_shader_parameter("rim_color", rim_color(_tier))
	material.set_shader_parameter("strength", strength)
	material.set_shader_parameter("sweep", 0.0)
	var layer := MeshInstance3D.new()
	layer.mesh = mesh
	layer.material_override = material
	layer.position.y = height
	add_child(layer)
	return material


func _play(material: ShaderMaterial, fade_seconds: float) -> void:
	var tween := create_tween()
	tween.tween_method(_set_parameter.bind(material, "sweep"), 0.0, 1.0, SWEEP_SECONDS).set_delay(_delay)
	tween.tween_method(_set_parameter.bind(material, "fade"), 0.0, 1.0, fade_seconds)


func _set_parameter(value: float, material: ShaderMaterial, parameter: StringName) -> void:
	material.set_shader_parameter(parameter, value)


func _flash_light(strength: float) -> void:
	if get_tree().get_node_count_in_group(LIGHT_GROUP) >= MAX_LIGHTS:
		return
	var light := OmniLight3D.new()
	light.light_color = core_color(_tier)
	light.light_energy = 4.0 * strength
	light.omni_range = minf(_beam.reach * 1.5, LONGEST_LIGHT_RANGE)
	light.position = Ground.to_world(_light_place(), 1.2)
	light.add_to_group(LIGHT_GROUP)
	add_child(light)
	create_tween().tween_property(light, "light_energy", 0.0, SWEEP_SECONDS + FADE_SECONDS)


func _light_place() -> Vector2:
	return Vector2.ZERO if _beam is BurstBeam else _direction * _beam.reach * 0.5
