class_name MeridianEffect
extends SpecialEffect
## The antique pistol's special: light runs together in the barrel, then a beam as long as the room
## stands there, brighter than noon.

const SHADER := preload("res://game/feedback/pistol/great_beam.gdshader")
const FLASH := preload("res://game/feedback/pistol/muzzle_flash.gdshader")
const BEAM_SECONDS := 1.6
const AFTERGLOW_SECONDS := 0.3
const HEIGHT := 0.8
const THREADS := 6
const THREADS_FROM := 2.6
const FLASH_SIZE := 5.0
const RINGS := 6
const RING_SHARE := 0.75
const DUSTS := 4

var _threads: Array[LightThread] = []


func _process(delta: float) -> void:
	super(delta)
	if not _is_released:
		for thread in _threads:
			thread.goal = _muzzle()


func _seconds_shown() -> float:
	return BEAM_SECONDS + AFTERGLOW_SECONDS


## From all around into the barrel.
func _show_windup() -> void:
	for i in THREADS:
		var from := global_position + Ground.to_world(
			Vector2.from_angle(TAU * (i + randf() * 0.5) / THREADS) * THREADS_FROM, randf_range(0.2, 1.8))
		var thread := LightThread.create(from, _muzzle(), CYAN if i % 2 else GOLD, randf() * TAU, 0.4, 0.8)
		add_child(thread)
		thread.run(create_tween().set_ignore_time_scale(true), WINDUP_SECONDS)
		_threads.append(thread)


func _show_release() -> void:
	_draw_beam(HEIGHT, false)
	_draw_beam(FLOOR_HEIGHT, true)
	_flash()
	var near := _add_light(GOLD, 2.2, 2.6)
	near.position.x = _beam.reach * 0.2
	var far := _add_light(CYAN, 2.2, 1.8)
	far.position.x = _beam.reach * 0.65
	var tween := _real_tween()
	for light: OmniLight3D in [near, far]:
		tween.tween_property(light, "light_energy", 0.0, AFTERGLOW_SECONDS).set_delay(BEAM_SECONDS - AFTERGLOW_SECONDS)
	for i in RINGS:
		tween.tween_callback(_add_ring.bind(_beam.reach * (i + 0.5) / RINGS)).set_delay(BEAM_SECONDS * 0.8 * i / RINGS)
	for i in DUSTS:
		tween.tween_callback(func() -> void: add_child(LightDust.create(_beam, Vector2.RIGHT, GOLD, true))).set_delay(
			BEAM_SECONDS * i / DUSTS)


func _draw_beam(height: float, is_shine: bool) -> void:
	var line := _beam as LineBeam
	var plane := GroundPlane.new()
	plane.cover(Vector2(line.reach, line.width))
	plane.center_offset.x = line.reach / 2.0
	var material := shader_material(SHADER, GOLD)
	material.set_shader_parameter("cold", CYAN)
	material.set_shader_parameter("size", plane.size)
	material.set_shader_parameter("muzzle", PistolShot.MUZZLE_AHEAD)
	material.set_shader_parameter("life", BEAM_SECONDS)
	material.set_shader_parameter("is_shine", is_shine)
	_add_mesh(plane, material).position.y = height
	tween_parameter(_real_tween(), material, &"seconds", 0.0, BEAM_SECONDS, BEAM_SECONDS)


func _flash() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(FLASH_SIZE, FLASH_SIZE * 0.8)
	plane.center_offset.x = PistolShot.MUZZLE_AHEAD + FLASH_SIZE * 0.3
	var material := ShaderMaterial.new()
	material.shader = FLASH
	material.set_shader_parameter("core_color", GOLD)
	material.set_shader_parameter("rim_color", CYAN)
	material.set_shader_parameter("seed", randf() * 50.0)
	_add_mesh(plane, material).position.y = HEIGHT
	tween_parameter(_real_tween(), material, &"fade", 0.0, 1.0, GLINT_SECONDS)
	var glint := _add_mesh(QuadMesh.new(), shader_material(SparkEffect.STAR_SHADER, GOLD))
	glint.position = Vector3(PistolShot.MUZZLE_AHEAD, HEIGHT, 0.0)
	glint.scale = Vector3.ONE * GLINT_SIZE * 0.6
	tween_parameter(_real_tween(), glint.material_override, &"fade", 0.0, 1.0, BEAM_SECONDS)


## Pressure that stands around the beam where it has passed.
func _add_ring(distance: float) -> void:
	var ring := BlastEffect.create((_beam as LineBeam).width * RING_SHARE, CYAN)
	ring.position = Vector3(distance, HEIGHT, 0.0)
	ring.rotation.z = PI / 2.0
	add_child(ring)


func _muzzle() -> Vector3:
	return global_transform * Vector3(PistolShot.MUZZLE_AHEAD, HEIGHT, 0.0)


func _light_color() -> Color:
	return GOLD
