class_name RoomAwakening
extends Node3D
## A hall that begins in the dark and lights up while its fight is won. It only shows, and decides nothing.

## From the first candle to the last, if everything fell at once.
const SECONDS := 1.6
## Absorbs floating point drift, so that a full share lights every candle.
const TOLERANCE := 0.001
const GLASS := preload("res://game/rooms/stained_glass.gdshader")
const FAR_STONE := preload("res://game/rooms/far_stone.gdshader")
## When the fight is won, light overflows for a moment.
const FLOOD_SECONDS := 1.4
const FLOOD_LIGHT := 0.7
## How much a full combo adds to the glow of the windows.
const BLAZE := 0.7

## How much of the usual light is left when the fight begins.
@export var darkest := 0.26
## How high the fires burn then.
@export var lowest_fire := 0.55
## Leaded glass near the fight, if the room has any.
@export var glass: Node3D
## What stands around the room, far away in the mist.
@export var nave: Node3D
## Large windows far away must not draw the eye, small ones may.
@export var far_glow := 0.32
## How bright the shapes between the room and the eye may be.
@export var near_shade := 0.38
@export var haze_color := Color(0.4, 0.44, 0.53)
## Down there the haze has swallowed everything, and up there it begins.
@export var haze_depth := Vector2(-4.0, 3.5)
@export var fires: Array[CandleLight] = []
## The coloured light on the floor and in the air.
@export var moonlight: Array[MeshInstance3D] = []

## From 0, when nothing is won, to 1.
var brightness: float:
	get:
		return _brightness
## They stand in the fight and wait for a blow of light, not for a victory.
var standing: Array[VotiveCandles] = []
## How much of the usual light there is.
var light_share: float:
	get:
		return lerpf(darkest, 1.0, _brightness) + _flood * FLOOD_LIGHT
## What a special leaves of every light but the sword's.
var hush := 1.0:
	set(value):
		if value != hush:
			hush = value
			_show()
## How high the combo is, from 0 to 1.
var blaze := 0.0:
	set(value):
		if value != blaze:
			blaze = value
			_show()

var _brightness := 1.0
var _wanted := 1.0
var _flood := 0.0
## Candles that a light is flying to.
var _awaited: Array[VotiveCandles] = []
var _glowing: Array[ShaderMaterial] = []


func _ready() -> void:
	var near_glass := _material(GLASS)
	var far_glass := _material(GLASS)
	far_glass.set_shader_parameter("strength", far_glow)
	_glowing.assign([near_glass, far_glass])
	if glass:
		for pane in _meshes(glass):
			pane.material_override = near_glass
	var far_stone := _material(FAR_STONE)
	far_stone.set_shader_parameter("haze", haze_color)
	far_stone.set_shader_parameter("near_shade", near_shade)
	far_stone.set_shader_parameter("haze_floor", haze_depth.x)
	far_stone.set_shader_parameter("haze_top", haze_depth.y)
	for part in _meshes(nave):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in part.mesh.get_surface_count():
			var is_glass := part.mesh.surface_get_material(i).resource_name.begins_with("glow")
			part.set_surface_override_material(i, far_glass if is_glass else far_stone)
	for light in moonlight:
		_glowing.append((light.mesh as PlaneMesh).material)
	_show()


func _process(delta: float) -> void:
	if _brightness == _wanted and _flood == 0.0:
		return
	_flood = move_toward(_flood, 0.0, delta / FLOOD_SECONDS)
	_brightness = move_toward(_brightness, _wanted, delta / SECONDS)
	_show()


func fall_dark() -> void:
	_brightness = 0.0
	_wanted = 0.0
	_awaited.clear()
	for votive in votives() + standing:
		votive.snuff()
	_show()


## Light that was won once stays.
func follow(share: float) -> void:
	_wanted = maxf(_wanted, share)


func flood() -> void:
	_flood = Preferences.flash_share
	_show()


## Where a light that leaves this place should fly: to the nearest dark candle, if one is earned already,
## or else to one that burns and will flare up.
func call_light(from: Vector3) -> VotiveCandles:
	var dark := _unclaimed()
	var goals := votives() if _missing(_wanted) <= 0 or dark.is_empty() else dark
	var nearest: VotiveCandles = goals[0]
	for votive in goals:
		if votive.global_position.distance_squared_to(from) < nearest.global_position.distance_squared_to(from):
			nearest = votive
	if not nearest.is_lit and not _awaited.has(nearest):
		_awaited.append(nearest)
	return nearest


func votives() -> Array[VotiveCandles]:
	var found: Array[VotiveCandles] = []
	found.assign(find_children("*", "VotiveCandles", false, false))
	return found


## Everything with an "awake" of its own.
func glowing() -> Array[ShaderMaterial]:
	return _glowing


func _show() -> void:
	# Whatever no light flies to catches fire by itself.
	for votive in _unclaimed().slice(0, maxi(0, _missing(_brightness))):
		votive.kindle()
	for votive in votives() + standing:
		votive.strength = hush
	for fire in fires:
		fire.strength = lerpf(lowest_fire, 1.0, _brightness) * hush
	for material in _glowing:
		material.set_shader_parameter("awake", (_brightness + blaze * BLAZE + _flood) * hush)


## How many more candles should burn at this brightness, not counting those that a light is flying to.
func _missing(share: float) -> int:
	var dark := votives().filter(func(votive: VotiveCandles) -> bool: return not votive.is_lit)
	var coming := dark.size() - _unclaimed().size()
	var burning := votives().size() - dark.size()
	return floori(votives().size() * share + TOLERANCE) - burning - coming


func _unclaimed() -> Array[VotiveCandles]:
	var dark: Array[VotiveCandles] = []
	dark.assign(votives().filter(
		func(votive: VotiveCandles) -> bool: return not votive.is_lit and not _awaited.has(votive)))
	return dark


func _meshes(root: Node) -> Array[MeshInstance3D]:
	var meshes: Array[MeshInstance3D] = []
	meshes.assign(root.find_children("*", "MeshInstance3D", true, false))
	return meshes


func _material(shader: Shader) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	return material
