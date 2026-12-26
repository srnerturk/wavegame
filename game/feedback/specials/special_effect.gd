@abstract
class_name SpecialEffect
extends Node3D
## What a special attack looks like. It gathers around its bearer while time slows down, and
## breaks loose when the blow lands. Runs in real time, so slow motion cannot stretch it.

## From the moment the blow lands.
const SECONDS := 1.0
const WINDUP_SECONDS := 0.4
## Pale, because orange is kept for fire that hurts the player.
const GOLD := Color(1.0, 0.86, 0.5)
const DAWN := Color(1.0, 0.5, 0.62)
const CYAN := Color(0.3, 0.85, 1.0)
const ICE := Color(0.3, 0.72, 1.0)
const FLOOR_HEIGHT := 0.04
const SECOND_WAVE_DELAY := 0.12
const SECOND_WAVE_SHARE := 0.7
const GLINT_SIZE := 6.0
const GLINT_SECONDS := 0.3

var _beam: Beam
var _bearer: Player
var _is_released := false


static func create(sword_id: StringName, beam: Beam, bearer: Player) -> SpecialEffect:
	var effect: SpecialEffect
	match sword_id:
		&"spear":
			effect = HorizonEffect.new()
		&"hammer":
			effect = SunfallEffect.new()
		&"daggers":
			effect = ThousandCutsEffect.new()
		&"whip":
			effect = CometTailEffect.new()
		&"antique_pistol":
			effect = MeridianEffect.new()
		_:
			effect = SunriseEffect.new()
	effect._beam = beam
	effect._bearer = bearer
	return effect


func _ready() -> void:
	_follow_bearer()
	_show_windup()


func _process(_delta: float) -> void:
	if not _is_released:
		_follow_bearer()


## The blow lands here and now.
func release(placed: PlacedBeam) -> void:
	_is_released = true
	# The great moment shines in full, and everything else makes room.
	SharedLight.claim(self, SharedLight.LARGEST, SECOND_WAVE_DELAY + GLINT_SECONDS, 1.0)
	_stand(Ground.to_world(placed.origin), placed.direction)
	_show_release()
	add_child(ScreenRipple.create(global_position))
	_leave_scar()
	_real_tween().tween_callback(queue_free).set_delay(_seconds_shown())


## How long it stays after the blow has landed.
func _seconds_shown() -> float:
	return SECONDS


@abstract func _show_windup() -> void


@abstract func _show_release() -> void


## The colour of the light it brings.
@abstract func _light_color() -> Color


## The ground remembers the blow longer than this show lasts.
func _leave_scar() -> void:
	var scar := GroundScar.create(_beam, _light_color())
	scar.transform = transform
	scar.position.y = GroundScar.HEIGHT
	add_sibling(scar)


## A glint, a wave to the edge of the blow, and a paler one behind it.
func _burst(second_color: Color) -> void:
	var glint := _add_mesh(QuadMesh.new(), shader_material(SparkEffect.STAR_SHADER, _light_color()))
	glint.position.y = 1.0
	glint.scale = Vector3.ONE * GLINT_SIZE
	add_child(BlastEffect.create(_beam.reach, _light_color()))
	var tween := _real_tween()
	tween_parameter(tween, glint.material_override, &"fade", 0.0, 1.0, GLINT_SECONDS)
	var follow := func() -> void: add_child(BlastEffect.create(_beam.reach * SECOND_WAVE_SHARE, second_color))
	tween.tween_callback(follow).set_delay(SECOND_WAVE_DELAY)


func _follow_bearer() -> void:
	_stand(_bearer.global_position, _bearer.aim)


func _stand(place: Vector3, direction: Vector2) -> void:
	global_position = place
	rotation.y = -direction.angle()


func _real_tween() -> Tween:
	return create_tween().set_parallel().set_ignore_time_scale(true)


func _add_mesh(mesh: Mesh, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	return instance


## A sun drawn on the floor, as wide as the blow.
func _add_sigil(color: Color) -> ShaderMaterial:
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * _beam.reach * 2.0
	var material := shader_material(preload("res://game/feedback/specials/sigil.gdshader"), color)
	_add_mesh(plane, material).position.y = FLOOR_HEIGHT
	return material


func _add_light(color: Color, height: float, energy: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = energy * Preferences.flash_share
	light.omni_range = 9.0
	light.position.y = height
	add_child(light)
	return light


static func shader_material(shader: Shader, color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("color", color)
	return material


static func light_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = color
	return material


static func tween_parameter(
	tween: Tween, material: ShaderMaterial, parameter: StringName, from: float, to: float, seconds: float
) -> MethodTweener:
	var change := func(value: float) -> void: material.set_shader_parameter(parameter, value)
	return tween.tween_method(change, from, to, seconds)
