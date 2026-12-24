class_name BodyTint
## A coat of colour over a whole body and all it carries.


static func lay_over(body: Node3D, color: Color) -> void:
	var coat := StandardMaterial3D.new()
	coat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	coat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	coat.albedo_color = color
	_cover(body, coat)


static func clear(body: Node3D) -> void:
	_cover(body, null)


static func _cover(body: Node3D, coat: Material) -> void:
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		mesh.material_overlay = coat
