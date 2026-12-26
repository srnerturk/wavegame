class_name KnightLook
## Dresses the knight in the colours he has earned. The model stays the same; every look has a pattern of
## its own that is sewn to the cloth.

const SHADER := preload("res://game/characters/knight_look.gdshader")
## In the order of the numbers in the shader, which begin at 1.
const LOOKS: Array[StringName] = [
	&"look_ember", &"look_frost", &"look_ink", &"look_marble", &"look_dawn", &"look_candle"]

## A body as it was imported, and the same one that knows where its corners were sewn.
static var _sewn: Dictionary[Mesh, ArrayMesh] = {}
static var _materials: Dictionary[String, ShaderMaterial] = {}


## The model is anything that has the knight's body in it. No look, or one that nobody knows, is the usual knight.
static func wear(model: Node, look_id: StringName) -> void:
	ToonLook.dress(model)
	if look_id not in LOOKS:
		return
	var skin := skin_of(model)
	skin.mesh = _sew(skin.mesh)
	for i in skin.mesh.get_surface_count():
		var surface := skin.mesh.surface_get_material(i).resource_name
		# The light behind the visor stays what it is.
		if not surface.begins_with("glow"):
			skin.set_surface_override_material(i, _material(look_id, surface))


## The body itself, without anything it carries.
static func skin_of(model: Node) -> MeshInstance3D:
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mesh.skin:
			return mesh
	return null


static func _material(look_id: StringName, surface: String) -> ShaderMaterial:
	var dress := "%s/%s" % [look_id, surface]
	if not _materials.has(dress):
		var material := ShaderMaterial.new()
		material.shader = SHADER
		material.set_shader_parameter("metal", 1.0 if surface.begins_with("metal") else 0.0)
		material.set_shader_parameter("look", LOOKS.find(look_id) + 1)
		ToonLook.adopt(dress, material)
		_materials[dress] = material
	return _materials[dress]


## Bones bend the body before the shader sees it, so every corner also carries its place at rest:
## how far ahead, how high, and how far to the side.
static func _sew(body: Mesh) -> ArrayMesh:
	if body in _sewn.values():
		return body
	if not _sewn.has(body):
		var sewn := ArrayMesh.new()
		for i in body.get_surface_count():
			var arrays := body.surface_get_arrays(i)
			arrays[Mesh.ARRAY_CUSTOM0] = _places_at_rest(arrays[Mesh.ARRAY_VERTEX])
			var format := Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
			format |= (body as ArrayMesh).surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
			sewn.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, format)
			sewn.surface_set_material(i, body.surface_get_material(i))
		_sewn[body] = sewn
	return _sewn[body]


## The model looks along its own z until its bones turn it.
static func _places_at_rest(corners: PackedVector3Array) -> PackedFloat32Array:
	var places := PackedFloat32Array()
	places.resize(corners.size() * 3)
	for i in corners.size():
		places[i * 3] = corners[i].z
		places[i * 3 + 1] = corners[i].y
		places[i * 3 + 2] = corners[i].x
	return places
