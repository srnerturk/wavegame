class_name IceCrystals
extends MultiMeshInstance3D
## Crystals that shoot out of the ground and melt away again.

const SHADER := preload("res://game/feedback/elements/ice.gdshader")
const HEIGHT := 1.0
const RADIUS := 0.17
const GROW_SECONDS := 1.0
const MELT_SECONDS := 0.25

static var _crystal: CylinderMesh

var _material := SpecialEffect.shader_material(SHADER, SpecialEffect.ICE)


## Every place is the foot of a crystal; its y axis is the way it grows and how tall it gets.
func _stand_at(places: Array[Transform3D], delays: PackedFloat32Array) -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = _crystal_mesh()
	multimesh.instance_count = places.size()
	for index in places.size():
		multimesh.set_instance_transform(index, places[index])
		multimesh.set_instance_custom_data(index, Color(delays[index], 0.0, 0.0))


func _ready() -> void:
	_material.set_shader_parameter("half_height", HEIGHT / 2.0)
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	SpecialEffect.tween_parameter(create_tween(), _material, &"seconds", 0.0, GROW_SECONDS, GROW_SECONDS)


func melt() -> void:
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, _material, &"melted", 0.0, 1.0, MELT_SECONDS)
	tween.tween_callback(queue_free)


## Leans outwards from the middle of a circle.
static func _leaning(at: Vector2, lean: float, tall: float, thick: float) -> Transform3D:
	var outwards := Ground.to_world(at.normalized())
	var axis := Vector3.UP.cross(outwards).normalized()
	var turned := Basis(axis, lean) * Basis(Vector3.UP, randf() * TAU)
	return Transform3D(turned * Basis.from_scale(Vector3(thick, tall, thick)), Ground.to_world(at))


static func _crystal_mesh() -> CylinderMesh:
	if _crystal == null:
		_crystal = CylinderMesh.new()
		_crystal.height = HEIGHT
		_crystal.bottom_radius = RADIUS
		_crystal.top_radius = 0.0
		_crystal.radial_segments = 5
		_crystal.rings = 2
	return _crystal
