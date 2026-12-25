class_name LightFlames
extends MultiMeshInstance3D
## Tongues of pale gold fire that leap out of the ground.

const SHADER := preload("res://game/feedback/boons/light_flame.gdshader")
const WIDTH_SHARE := 0.62

static var _tongue: QuadMesh

var _material := ShaderMaterial.new()
var _seconds := 0.0
var _is_endless := false


## Each spot is a place on the ground plane, and in z when it is lit, in seconds.
static func create(spots: Array[Vector3], height: float, life: float) -> LightFlames:
	var flames := LightFlames.new()
	flames._material.shader = SHADER
	flames.multimesh = MultiMesh.new()
	flames.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	flames.multimesh.use_custom_data = true
	flames.multimesh.mesh = _tongue_mesh()
	flames.multimesh.instance_count = spots.size()
	for index in spots.size():
		var spot := spots[index]
		var tall := height * randf_range(0.6, 1.1)
		var size := Basis.from_scale(Vector3(tall * WIDTH_SHARE, tall, 1.0))
		flames.multimesh.set_instance_transform(index, Transform3D(size, Ground.to_world(Vector2(spot.x, spot.y))))
		var burning := life * randf_range(0.75, 1.0)
		flames.multimesh.set_instance_custom_data(index, Color(spot.z, burning, randf()))
		flames._seconds = maxf(flames._seconds, spot.z + burning)
	return flames


## Burns until whoever carries it is gone.
func endless() -> LightFlames:
	_is_endless = true
	return self


func _ready() -> void:
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 1.0
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, _material, &"seconds", 0.0, _seconds, _seconds)
	if _is_endless:
		tween.set_loops()
	else:
		tween.tween_callback(queue_free)


static func _tongue_mesh() -> QuadMesh:
	if _tongue == null:
		_tongue = QuadMesh.new()
		_tongue.center_offset.y = 0.5
	return _tongue
