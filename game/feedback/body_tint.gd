class_name BodyTint
## Coats of colour over a whole body and all it carries. The red of a warning lies over every other one.

const VEIL := preload("res://game/characters/menace_veil.tres")


static func lay_over(body: Node3D, color: Color) -> void:
	var coat := StandardMaterial3D.new()
	coat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	coat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	coat.albedo_color = color
	coat.next_pass = VEIL
	for mesh in _meshes(body):
		mesh.material_overlay = coat


## Takes the colour away, and leaves the warning.
static func clear(body: Node3D) -> void:
	for mesh in _meshes(body):
		var menace: Variant = mesh.get_instance_shader_parameter(&"menace")
		mesh.material_overlay = VEIL if menace is float and menace > 0.0 else null


## Its red stays visible in the brightest light. A coat of colour brings the veil along.
static func warn(body: Node3D, is_warning: bool) -> void:
	for mesh in _meshes(body):
		if is_warning and mesh.material_overlay == null:
			mesh.material_overlay = VEIL
		elif not is_warning and mesh.material_overlay == VEIL:
			mesh.material_overlay = null


## Without the lights that hang on it: they are drawn on flat squares, which a coat would make visible.
static func _meshes(body: Node3D) -> Array[MeshInstance3D]:
	var meshes: Array[MeshInstance3D] = []
	meshes.assign(body.find_children("*", "MeshInstance3D", true, false).filter(
		func(mesh: MeshInstance3D) -> bool: return not mesh.mesh is QuadMesh))
	return meshes
