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
## The special's own show stands on top of this, so the beam itself stays modest.
const SPECIAL_STRENGTH := 1.2
const FINISHER_FADE_SECONDS := 0.24
const WHIP_TIP_STRENGTH := 1.3
const CREST_STRENGTH := 0.8
const CREST_RISE := 1.3
## A critical blow is white with gold, whatever the combo.
const CRITICAL_CORE := Color(1.0, 0.97, 0.86)
const CRITICAL_RIM := Color(1.0, 0.76, 0.26)
const CRITICAL_STRENGTH := 1.9
## A blow against the knight has the colours of danger.
const HOSTILE_CORE := Color(0.85, 0.1, 0.04)
const HOSTILE_RIM := BlastEffect.DANGER_COLOR
const SPECIAL_FADE_SECONDS := 0.45
const LIGHT_ENERGY := 3.0
const LIGHT_HEIGHT := 2.2
const LONGEST_LIGHT_RANGE := 14.0
const MAX_LIGHTS := 8
## However much shines already, the knight's blows keep half of their light: they show where the rules strike.
const FAINTEST := 0.5
const LIGHT_GROUP := "beam_lights"

## Whether it bursts into light.
var is_critical := false

var _beam: Beam
var _direction: Vector2
var _tier: int
var _sweep_sign: float
var _delay: float
## How far its left side rises, in degrees.
var _slope := 0.0
var _is_special := false
var _is_hostile := false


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


func sloping(degrees: float) -> BeamEffect:
	_slope = degrees
	return self


func as_special() -> BeamEffect:
	_is_special = true
	return self


func as_hostile() -> BeamEffect:
	_is_hostile = true
	return self


func as_critical() -> BeamEffect:
	is_critical = true
	return self


func _ready() -> void:
	var mesh := BeamMesh.build(_beam, _direction, _sweep_sign)
	var leaves_trail := _beam.is_finisher or _is_special or is_critical
	var strength := 1.0
	if _is_special:
		strength = SPECIAL_STRENGTH
	elif _beam.is_finisher:
		strength = FINISHER_STRENGTH
	if is_critical:
		strength = maxf(strength, lerpf(1.0, CRITICAL_STRENGTH, Preferences.flash_share))
	var share := _share_of_light(strength + (TRAIL_STRENGTH + CREST_STRENGTH if leaves_trail else 0.0))
	strength *= share
	var fade := FADE_SECONDS
	if _is_special:
		fade = SPECIAL_FADE_SECONDS
	elif _beam.is_finisher or is_critical:
		fade = FINISHER_FADE_SECONDS
	_play(_add_layer(mesh, HEIGHT, strength).material_override, fade)
	if _beam is WhipBeam:
		var tip := BeamMesh.build_tip(_beam as WhipBeam, _direction, _sweep_sign)
		_play(_add_layer(tip, HEIGHT, strength * WHIP_TIP_STRENGTH).material_override, fade)
	if leaves_trail:
		_play(_add_layer(mesh, TRAIL_HEIGHT, TRAIL_STRENGTH * share).material_override, TRAIL_SECONDS)
		_raise_crest(mesh, fade, share)
	_flash_light(strength)
	_scatter_dust(share)
	if _beam is BurstBeam:
		_open_outwards()
	create_tween().tween_callback(queue_free).set_delay(
		_delay + SWEEP_SECONDS + maxf(TRAIL_SECONDS, LightDust.LIFE_SECONDS)
	)


## A blow against the knight is a warning and shines in full.
func _share_of_light(brightness: float) -> float:
	if _is_hostile:
		return 1.0
	return SharedLight.claim(
		self, SharedLight.of_beam(_beam, brightness), _delay + SWEEP_SECONDS + FADE_SECONDS, FAINTEST)


## The motes stay behind when the blade has passed.
func _scatter_dust(share: float) -> void:
	var scatter := func() -> void:
		var dust := LightDust.create(_beam, _direction, _rim(), _is_special)
		dust.amount = maxi(1, roundi(dust.amount * share))
		add_child(dust)
	create_tween().tween_callback(scatter).set_delay(_delay + SWEEP_SECONDS)


## A second blade of light that lifts off the first one: the mark of a mighty blow.
func _raise_crest(mesh: Mesh, fade: float, share: float) -> void:
	var crest := _add_layer(mesh, HEIGHT, CREST_STRENGTH * share)
	_play(crest.material_override, fade * 1.5)
	var tween := create_tween()
	tween.tween_property(crest, "position:y", HEIGHT + CREST_RISE, fade * 1.5).set_delay(_delay + SWEEP_SECONDS)


func _open_outwards() -> void:
	scale = Vector3(0.3, 1.0, 0.3)
	create_tween().tween_property(self, "scale", Vector3.ONE, SWEEP_SECONDS)


static func core_color(tier: int) -> Color:
	return CORE_COLORS[tier]


static func rim_color(tier: int) -> Color:
	return RIM_COLORS[tier]


func _core() -> Color:
	if _is_hostile:
		return HOSTILE_CORE
	return CRITICAL_CORE if is_critical else core_color(_tier)


func _rim() -> Color:
	if _is_hostile:
		return HOSTILE_RIM
	return CRITICAL_RIM if is_critical else rim_color(_tier)


func _add_layer(mesh: Mesh, height: float, strength: float) -> MeshInstance3D:
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("core_color", _core())
	material.set_shader_parameter("rim_color", _rim())
	material.set_shader_parameter("strength", strength)
	material.set_shader_parameter("sweep", 0.0)
	material.set_shader_parameter("size", BeamMesh.size_of(_beam))
	material.set_shader_parameter("has_tip", 0.0 if _beam is BurstBeam or _beam is RingBeam else 1.0)
	material.set_shader_parameter("is_straight", 1.0 if _beam is LineBeam or _beam is TwinBeam else 0.0)
	var layer := MeshInstance3D.new()
	layer.mesh = mesh
	layer.material_override = material
	layer.position.y = height
	# What lies on the floor stays flat.
	if height > TRAIL_HEIGHT:
		layer.basis = Basis(Ground.to_world(_direction), deg_to_rad(_slope))
	add_child(layer)
	return layer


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
	light.light_color = _core()
	light.light_energy = LIGHT_ENERGY * strength * Preferences.flash_share
	light.omni_range = minf(_beam.reach * 1.5, LONGEST_LIGHT_RANGE)
	light.position = Ground.to_world(_light_place(), LIGHT_HEIGHT)
	light.add_to_group(LIGHT_GROUP)
	add_child(light)
	create_tween().tween_property(light, "light_energy", 0.0, SWEEP_SECONDS + FADE_SECONDS)


func _light_place() -> Vector2:
	return Vector2.ZERO if _beam is BurstBeam else _direction * _beam.reach * 0.5
