class_name LightThread
extends MeshInstance3D
## A thread of light that is drawn from one place and runs into another, which may move meanwhile.

const SHADER := preload("res://game/feedback/boons/light_thread.gdshader")
const FACES := 40
## It is laid out by the graphics card, so nobody else knows where it is.
const EVERYWHERE := AABB(Vector3.ONE * -20.0, Vector3.ONE * 40.0)

var goal: Vector3:
	set(value):
		goal = value
		_material.set_shader_parameter("goal", goal)

var _material: ShaderMaterial


## How high it swings over the straight way, and how far to the side.
static func create(from: Vector3, to: Vector3, color: Color, phase: float, rise: float, aside := 0.0) -> LightThread:
	var thread := LightThread.new()
	thread._material = SpecialEffect.shader_material(SHADER, color)
	var side := (to - from).cross(Vector3.UP).normalized() * aside
	thread._material.set_shader_parameter("start", from)
	thread._material.set_shader_parameter("middle", (from + to) / 2.0 + Vector3.UP * rise + side)
	thread._material.set_shader_parameter("phase", phase)
	thread.goal = to
	return thread


func _ready() -> void:
	var strip := PlaneMesh.new()
	strip.size = Vector2.ONE
	strip.subdivide_width = FACES
	mesh = strip
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = EVERYWHERE


## Its head runs ahead, and its end follows.
func run(tween: Tween, seconds: float) -> void:
	SpecialEffect.tween_parameter(tween, _material, &"head", 0.0, 1.0, seconds * 0.6).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	SpecialEffect.tween_parameter(tween, _material, &"tail", 0.0, 1.15, seconds * 0.4)
