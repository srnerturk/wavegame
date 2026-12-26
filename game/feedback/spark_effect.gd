class_name SparkEffect
extends CPUParticles3D
## A glint where a beam bites, and light that flies on the way the blow was going.

const GROUP := "sparks"
## A blow that hits a whole crowd shows this many at most.
const MOST := 12
const STREAKS := 7
const FINISHER_STREAKS := 14
const STREAK_SIZE := Vector3(0.035, 0.45, 0.035)
const STAR_SHADER := preload("res://game/feedback/star.gdshader")
const STAR_SIZE := 1.3
const FINISHER_STAR_SIZE := 2.1
const STAR_SECONDS := 0.16
const LIGHT_SHADER := preload("res://game/feedback/strike_light.gdshader")
const LIGHT_SIZE := Vector2(2.4, 1.7)
const FINISHER_LIGHT_SIZE := Vector2(3.6, 2.6)
const LIGHT_SECONDS := 0.2
## What the star and the fan pour together, and how little of it always shows where a blow has landed.
const LIGHT := 0.8
const FAINTEST := 0.35

var _star_size: float
var _light_size: Vector2
var _away: Vector2


## Null when there are enough sparks already.
static func try_create(tree: SceneTree, away: Vector2, spark_color: Color, is_finisher: bool) -> SparkEffect:
	if tree.get_node_count_in_group(GROUP) >= MOST:
		return null
	var effect := SparkEffect.new()
	effect.amount = FINISHER_STREAKS if is_finisher else STREAKS
	effect.direction = Ground.to_world(away, 0.35)
	effect.color = spark_color
	effect._star_size = FINISHER_STAR_SIZE if is_finisher else STAR_SIZE
	effect._light_size = FINISHER_LIGHT_SIZE if is_finisher else LIGHT_SIZE
	effect._away = away
	return effect


func _ready() -> void:
	add_to_group(GROUP)
	var share := SharedLight.claim(self, LIGHT * _star_size, STAR_SECONDS, FAINTEST)
	amount = ceili(amount * share)
	var streak := BoxMesh.new()
	streak.size = STREAK_SIZE
	var material := SpecialEffect.light_material(Color.WHITE)
	material.vertex_color_use_as_albedo = true
	streak.material = material
	mesh = streak
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	particle_flag_align_y = true
	lifetime = 0.28
	one_shot = true
	explosiveness = 1.0
	spread = 28.0
	gravity = Vector3(0.0, -9.0, 0.0)
	initial_velocity_min = 5.0
	initial_velocity_max = 12.0
	scale_amount_min = 0.5
	scale_amount_max = 1.0
	scale_amount_curve = ShatterEffect.shrinking_curve()
	finished.connect(queue_free)
	emitting = true
	_add_star(share)
	if share >= SharedLight.ADORNED:
		_throw_light()


func _add_star(share: float) -> void:
	var star := MeshInstance3D.new()
	star.mesh = QuadMesh.new()
	var material := SpecialEffect.shader_material(STAR_SHADER, color)
	star.material_override = material
	star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	star.scale = Vector3.ONE * _star_size
	add_child(star)
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, material, &"fade", 1.0 - share, 1.0, STAR_SECONDS)
	tween.tween_callback(star.queue_free)


func _throw_light() -> void:
	var fan := PlaneMesh.new()
	fan.size = _light_size
	var material := SpecialEffect.shader_material(LIGHT_SHADER, color)
	material.set_shader_parameter("seed", randf() * 50.0)
	var light := MeshInstance3D.new()
	light.mesh = fan
	light.material_override = material
	light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light.position = Ground.to_world(_away * _light_size.x / 2.0)
	light.rotation.y = -_away.angle()
	add_child(light)
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, material, &"fade", 0.0, 1.0, LIGHT_SECONDS)
	tween.tween_callback(light.queue_free)
