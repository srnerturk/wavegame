class_name PistolShot
extends Node3D
## Bullets of light from the antique pistol: one flash at the muzzle, a thin way through the air for each
## bullet that ends where the rules let it end, and sparks there. Place it where the beam begins.

const TRACER := preload("res://game/feedback/pistol/tracer.gdshader")
const FLASH := preload("res://game/feedback/pistol/muzzle_flash.gdshader")
const SECONDS := 0.4
const TRACE_SECONDS := 0.22
const HEAVY_TRACE_SECONDS := 0.34
const FLASH_SECONDS := 0.12
## What the shader needs until the bullet has arrived.
const FLIGHT_SECONDS := 0.045
const HEIGHT := 0.8
const MUZZLE_AHEAD := 0.75
const FLASH_SIZE := 1.7
const HEAVY_FLASH_SIZE := 2.6
const RING_RADIUS := 0.75
const LIGHT_ENERGY := 2.4
const LIGHT_RANGE := 5.0

var _bullets: Array[PlacedBeam] = []
var _tier: int
var _is_from_muzzle: bool
var _is_critical := false


## A bullet that comes back from a wall leaves no muzzle.
static func create(placed: PlacedBeam, tier: int, is_from_muzzle := true) -> PistolShot:
	return _create([placed], tier, is_from_muzzle)


## All that is left in the drum at once. The bullets begin at the same place.
static func fan(bullets: Array[PlacedBeam], tier: int) -> PistolShot:
	return _create(bullets, tier, true)


static func _create(bullets: Array[PlacedBeam], tier: int, is_from_muzzle: bool) -> PistolShot:
	var shot := PistolShot.new()
	shot._bullets = bullets
	shot._tier = tier
	shot._is_from_muzzle = is_from_muzzle
	return shot


func as_critical() -> PistolShot:
	_is_critical = true
	return self


func _ready() -> void:
	for bullet in _bullets:
		_draw_way(bullet)
	if _is_from_muzzle and not _bullets.is_empty():
		_flash()
	create_tween().tween_callback(queue_free).set_delay(SECONDS)


func _core() -> Color:
	return BeamEffect.CRITICAL_CORE if _is_critical else BeamEffect.core_color(_tier)


func _rim() -> Color:
	return BeamEffect.CRITICAL_RIM if _is_critical else BeamEffect.rim_color(_tier)


func _is_heavy() -> bool:
	return _is_critical or _bullets.size() > 1 or _bullets[0].beam.is_finisher


func _draw_way(bullet: PlacedBeam) -> void:
	var line := bullet.beam as LineBeam
	var is_heavy := _is_critical or line.is_finisher
	var plane := GroundPlane.new()
	plane.cover(Vector2(line.reach, line.width))
	plane.center_offset.x = line.reach / 2.0
	var material := _dyed(TRACER)
	material.set_shader_parameter("size", plane.size)
	material.set_shader_parameter("richness", float(_tier) / (BeamEffect.CORE_COLORS.size() - 1))
	material.set_shader_parameter("weight", 1.0 if is_heavy else 0.0)
	material.set_shader_parameter("muzzle", MUZZLE_AHEAD if _is_from_muzzle else 0.0)
	var life := HEAVY_TRACE_SECONDS if is_heavy else TRACE_SECONDS
	material.set_shader_parameter("life", life)
	_add_mesh(plane, material, bullet.direction)
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, material, &"seconds", 0.0, life, life)
	create_tween().tween_callback(_spark_at.bind(bullet, is_heavy)).set_delay(FLIGHT_SECONDS)


## Light sprays back from what the bullet has struck.
func _spark_at(bullet: PlacedBeam, is_heavy: bool) -> void:
	var sparks := SparkEffect.try_create(get_tree(), -bullet.direction, _rim(), is_heavy)
	if sparks == null:
		return
	sparks.position = Ground.to_world(bullet.direction * bullet.beam.reach, HEIGHT)
	add_child(sparks)


func _flash() -> void:
	var direction := _bullets[_bullets.size() / 2].direction
	var size := HEAVY_FLASH_SIZE if _is_heavy() else FLASH_SIZE
	var plane := PlaneMesh.new()
	plane.size = Vector2(size, size * 0.8)
	# The muzzle is a fifth of the way into the picture.
	plane.center_offset.x = MUZZLE_AHEAD + size * 0.3
	var material := _dyed(FLASH)
	material.set_shader_parameter("seed", randf() * 50.0)
	_add_mesh(plane, material, direction)
	SpecialEffect.tween_parameter(create_tween(), material, &"fade", 0.0, 1.0, FLASH_SECONDS)
	var muzzle := Ground.to_world(direction * MUZZLE_AHEAD, HEIGHT)
	_light_up(muzzle)
	if _is_heavy():
		_press_ring(muzzle, direction)


func _light_up(place: Vector3) -> void:
	if get_tree().get_node_count_in_group(BeamEffect.LIGHT_GROUP) >= BeamEffect.MAX_LIGHTS:
		return
	var light := OmniLight3D.new()
	light.light_color = _core()
	light.light_energy = LIGHT_ENERGY * Preferences.flash_share
	light.omni_range = LIGHT_RANGE
	light.position = place + Vector3.UP
	light.add_to_group(BeamEffect.LIGHT_GROUP)
	add_child(light)
	create_tween().tween_property(light, "light_energy", 0.0, FLASH_SECONDS * 1.5)


## The air gives way before the muzzle.
func _press_ring(place: Vector3, direction: Vector2) -> void:
	var ring := BlastEffect.create(RING_RADIUS, _rim())
	ring.position = place + Ground.to_world(direction * 0.3)
	ring.basis = Basis(Vector3.UP, -direction.angle()) * Basis(Vector3.BACK, PI / 2.0)
	add_child(ring)


func _dyed(shader: Shader) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("core_color", _core())
	material.set_shader_parameter("rim_color", _rim())
	return material


func _add_mesh(mesh: Mesh, material: ShaderMaterial, direction: Vector2) -> void:
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	shown.material_override = material
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shown.position.y = HEIGHT
	shown.rotation.y = -direction.angle()
	add_child(shown)
