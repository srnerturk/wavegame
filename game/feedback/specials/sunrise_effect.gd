class_name SunriseEffect
extends SpecialEffect
## Dawn's special: a sun is drawn on the floor, then pillars of light rise from it, ring by ring.

const PILLAR_SHADER := preload("res://game/feedback/specials/pillar.gdshader")
## Share of the reach, and how many pillars stand there.
const RINGS := [[0.3, 5], [0.6, 9], [0.92, 14]]
const RING_DELAY := 0.13
const PILLAR_RADIUS := 0.42
const PILLAR_HEIGHT := 5.0
const RISE_SECONDS := 0.9

var _sigil: ShaderMaterial


func _show_windup() -> void:
	_sigil = _add_sigil(GOLD)
	tween_parameter(_real_tween(), _sigil, &"grown", 0.0, 1.0, WINDUP_SECONDS).set_ease(Tween.EASE_OUT)


func _show_release() -> void:
	var material := shader_material(PILLAR_SHADER, GOLD)
	material.set_shader_parameter("tip_color", DAWN)
	var pillars := MultiMeshInstance3D.new()
	pillars.multimesh = _create_pillars()
	pillars.material_override = material
	pillars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pillars)
	var light := _add_light(GOLD, 3.0, 2.5)
	var tween := _real_tween()
	tween_parameter(tween, material, &"seconds", 0.0, RISE_SECONDS, RISE_SECONDS)
	tween_parameter(tween, _sigil, &"fade", 0.0, 1.0, SECONDS)
	tween.tween_property(light, "light_energy", 0.0, RISE_SECONDS)
	add_child(LightDust.create_around(_beam.reach, GOLD))
	_burst(DAWN)


func _create_pillars() -> MultiMesh:
	var pillar := CylinderMesh.new()
	pillar.top_radius = PILLAR_RADIUS * 0.8
	pillar.bottom_radius = PILLAR_RADIUS
	pillar.height = PILLAR_HEIGHT
	pillar.radial_segments = 12
	pillar.rings = 1
	pillar.cap_top = false
	pillar.cap_bottom = false
	var pillars := MultiMesh.new()
	pillars.transform_format = MultiMesh.TRANSFORM_3D
	pillars.use_custom_data = true
	pillars.mesh = pillar
	pillars.instance_count = RINGS.reduce(func(sum: int, ring: Array) -> int: return sum + ring[1], 0)
	var index := 0
	for ring in RINGS.size():
		var count: int = RINGS[ring][1]
		for i in count:
			var angle := TAU * (i + 0.5 * (ring % 2)) / count
			var place := Vector2.from_angle(angle) * _beam.reach * float(RINGS[ring][0])
			pillars.set_instance_transform(
				index, Transform3D(Basis.IDENTITY, Ground.to_world(place, PILLAR_HEIGHT / 2.0))
			)
			# When it rises, and how tall it gets.
			var height := randf_range(0.65, 1.0)
			pillars.set_instance_custom_data(index, Color(ring * RING_DELAY, height, 0.0))
			index += 1
	return pillars

func _light_color() -> Color:
	return GOLD
