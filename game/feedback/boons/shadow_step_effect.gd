class_name ShadowStepEffect
extends BoonEffect
## The shadow that the dash has left behind snaps back to the knight, and brings the dash with it.

const SHADER := preload("res://game/feedback/boons/shade.gdshader")
const SNAP_SECONDS := 0.24
const FADE_SECONDS := 0.32
## Paler ones lag behind the first, as shares of the way.
const LAGS: Array[float] = [0.0, 0.14, 0.28]
const ARRIVAL_RADIUS := 1.0

var _bearer: Player
var _from: Vector3
var _shades: Array[Node3D] = []
var _materials: Array[ShaderMaterial] = []
var _way := 0.0


func _init(bearer: Player, from: Vector3) -> void:
	_bearer = bearer
	_from = from


func _ready() -> void:
	for lag in LAGS:
		_add_shade(lag)
	_follow()
	var tween := create_tween()
	tween.tween_property(self, "_way", 1.0, SNAP_SECONDS).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tween.tween_callback(_arrive)
	tween.tween_interval(FADE_SECONDS)
	tween.tween_callback(queue_free)


func _process(_delta: float) -> void:
	_follow()


## Where the shadow is now.
func shade_place() -> Vector3:
	return _from.lerp(_bearer.global_position, _way)


func _add_shade(lag: float) -> void:
	var shade := _bearer.copy_pose()
	var material := SpecialEffect.shader_material(SHADER, SPARK)
	material.set_shader_parameter("torn", lag * 1.6)
	for mesh: MeshInstance3D in shade.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)
	_shades.append(shade)
	_materials.append(material)


func _follow() -> void:
	var pose := _bearer.pose_transform()
	for index in _shades.size():
		var share := maxf(0.0, _way - LAGS[index] * (1.0 - _way))
		var place := _from.lerp(_bearer.global_position, share)
		_shades[index].global_transform = Transform3D(pose.basis, pose.origin - _bearer.global_position + place)


func _arrive() -> void:
	global_position = _bearer.global_position
	for material in _materials:
		SpecialEffect.tween_parameter(
			create_tween(), material, &"torn", material.get_shader_parameter("torn"), 1.0, FADE_SECONDS)
	var ring := BlastEffect.create(ARRIVAL_RADIUS, SPARK)
	ring.position.y = SpellEffect.FLOOR_HEIGHT
	add_child(ring)
	_add_star(SPARK, 2.6, Vector3.UP)
