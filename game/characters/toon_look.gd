class_name ToonLook
## Dresses models in the game's own shaders. Blender names the surfaces: matte, metal, glow and stone.

const SHADER := preload("res://game/characters/toon.gdshader")
const STONE_SHADER := preload("res://game/rooms/stone.gdshader")

## Drawn once more over every body while there is water to reflect it. Stone has none.
static var mirror: Material:
	set(value):
		mirror = value
		for surface in _materials:
			_reflect(surface)

static var _materials: Dictionary[String, ShaderMaterial] = {}


static func dress(model: Node) -> void:
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var surface := mesh.mesh.surface_get_material(i)
			mesh.set_surface_override_material(i, _material(surface.resource_name if surface else ""))


## A mesh of its own that wears the shader, for what is drawn many times.
static func dressed(mesh: Mesh) -> Mesh:
	var copy: Mesh = mesh.duplicate()
	for i in copy.get_surface_count():
		var surface := copy.surface_get_material(i)
		copy.surface_set_material(i, _material(surface.resource_name if surface else ""))
	return copy


## Another dress for bodies, so that water shows it as well.
static func adopt(surface: String, material: ShaderMaterial) -> void:
	_materials[surface] = material
	_reflect(surface)


static func _material(surface: String) -> ShaderMaterial:
	if not _materials.has(surface):
		var material := ShaderMaterial.new()
		if surface.begins_with("stone"):
			material.shader = STONE_SHADER
		else:
			material.shader = SHADER
			material.set_shader_parameter("metal", 1.0 if surface.begins_with("metal") else 0.0)
			material.set_shader_parameter("glow", 1.0 if surface.begins_with("glow") else 0.0)
		_materials[surface] = material
		_reflect(surface)
	return _materials[surface]


static func _reflect(surface: String) -> void:
	if not surface.begins_with("stone"):
		_materials[surface].next_pass = mirror
