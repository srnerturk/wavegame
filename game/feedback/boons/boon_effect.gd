@abstract
class_name BoonEffect
extends Node3D
## What the gifts of the candle maker look like. Whoever starts one places it on the ground, says what the
## rules have decided, and forgets it: it ends by itself.
## The knight's own fire is pale gold, for orange belongs to what hurts him.

## No gift needs longer, however mighty it is.
const LONGEST_SECONDS := 1.9
const SPARK := Color(0.66, 0.46, 1.0)
const COLORS: Dictionary[Boon.Element, Color] = {
	Boon.Element.NONE: SpecialEffect.GOLD,
	Boon.Element.FIRE: SpecialEffect.GOLD,
	Boon.Element.ICE: SpecialEffect.ICE,
	Boon.Element.SPARK: SPARK,
}
const FLOOR_HEIGHT := 0.05
const LIGHT_HEIGHT := 1.6
const LIGHT_ENERGY := 2.2
const LIGHT_SECONDS := 0.3


## On an enemy that takes the element. Place it where the enemy stands.
static func touch(element: Boon.Element, is_paired := false, body_radius := ElementTouch.USUAL_RADIUS) -> BoonEffect:
	return ElementTouch.new(element, is_paired, body_radius)


## Over the beam of a finisher, a special attack or a landing. Place it where the beam begins.
static func blade(element: Boon.Element, placed: PlacedBeam) -> BoonEffect:
	return ElementBlade.new(element, placed)


## Over all beams of a swing, however they came to be. It needs no place: the relief tells where the ground is.
## The delay is that of the beam which comes back from a wall.
static func swing(element: Boon.Element, released: Swing, relief: Relief, reflection_delay := 0.0) -> BoonEffect:
	return ElementSwing.new(element, released, relief, reflection_delay)


## Behind one step of a dash, or behind all of it. Place it halfway between the two.
static func path(element: Boon.Element, from: Vector2, to: Vector2) -> BoonEffect:
	return ElementPath.new(element, to - from)


## Give it to a thrown light as a child. It burns until that light is gone.
static func flight(element: Boon.Element, width := ElementFlight.USUAL_WIDTH) -> BoonEffect:
	return ElementFlight.new(element, width)


## Lightning from one enemy to the next. Place it at the first.
static func leap(span: Vector2) -> BoonEffect:
	return SparkLeap.new(span)


## An enemy that died burning bursts. Place it where it stood.
static func ember_heart(reach: float) -> BoonEffect:
	return EmberHeartEffect.new(reach)


## The calm around a dash at the last moment. Place it where the knight stands.
static func still_snow(reach := BoonCatalog.STILL_SNOW_REACH) -> BoonEffect:
	return StillSnowEffect.new(reach)


## The knight's shadow comes back to him from there, and the dash with it.
static func shadow_step(bearer: Player, from: Vector3) -> ShadowStepEffect:
	return ShadowStepEffect.new(bearer, from)


static func crown_light(bearer: Player) -> BoonEffect:
	return LightCrown.new(bearer)


## The candle maker's gift: light runs from his candle into the knight's blade.
static func blessing(candle: Vector3, bearer: Player, element := Boon.Element.NONE) -> BoonEffect:
	return BlessingEffect.new(candle, bearer, element)


func _end_after(seconds: float) -> void:
	create_tween().tween_callback(queue_free).set_delay(seconds)


func _add_mesh(mesh: Mesh, material: Material, height := 0.0) -> MeshInstance3D:
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	shown.material_override = material
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shown.position.y = height
	add_child(shown)
	return shown


func _add_star(color: Color, size: float, place: Vector3, seconds := 0.25, share := 1.0) -> void:
	var material := SpecialEffect.shader_material(SparkEffect.STAR_SHADER, color)
	var star := _add_mesh(QuadMesh.new(), material)
	star.position = place
	star.scale = Vector3.ONE * size
	SpecialEffect.tween_parameter(create_tween(), material, &"fade", 1.0 - share, 1.0, seconds)


## Nothing when the beams have lit the room enough already.
func _flash_light(color: Color, reach: float, place := Vector3.UP * LIGHT_HEIGHT) -> void:
	if get_tree().get_node_count_in_group(BeamEffect.LIGHT_GROUP) >= BeamEffect.MAX_LIGHTS:
		return
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = LIGHT_ENERGY * Preferences.flash_share
	light.omni_range = minf(reach * 1.5, BeamEffect.LONGEST_LIGHT_RANGE)
	light.position = place
	light.add_to_group(BeamEffect.LIGHT_GROUP)
	add_child(light)
	var tween := create_tween()
	tween.tween_property(light, "light_energy", 0.0, LIGHT_SECONDS)
	tween.tween_callback(light.queue_free)


## Lightning of its own seed. It lives as long as the tween that drives it.
static func arcs_material(size: Vector2, bolts: int, life: float) -> ShaderMaterial:
	var material := SpecialEffect.shader_material(preload("res://game/feedback/boons/arcs.gdshader"), SPARK)
	material.set_shader_parameter("size", size)
	material.set_shader_parameter("bolts", bolts)
	material.set_shader_parameter("life", life)
	material.set_shader_parameter("seed", randf())
	return material


## Embers or frost on the ground.
static func floor_material(size: Vector2, element: Boon.Element) -> ShaderMaterial:
	var material := SpecialEffect.shader_material(
		preload("res://game/feedback/boons/element_floor.gdshader"), COLORS[element])
	var is_frost := element == Boon.Element.ICE
	material.set_shader_parameter("is_frost", is_frost)
	material.set_shader_parameter("pale", Color(0.86, 0.97, 1.0) if is_frost else Color(1.0, 0.98, 0.88))
	material.set_shader_parameter("size", size)
	return material
