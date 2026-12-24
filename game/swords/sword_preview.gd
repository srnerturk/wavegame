class_name SwordPreview
extends SubViewportContainer
## Shows a sword's own blade slowly turning, in a small world of its own.

const TURN_SPEED := 1.2
const VIEW_SIZE := 2.4
const BLADE_COLOR := Color(0.6, 1.0, 1.0)

var _blade_size: Vector3
var _blade := MeshInstance3D.new()


static func create(sword: SwordResource) -> SwordPreview:
	var preview := SwordPreview.new()
	preview._blade_size = sword.blade_size
	return preview


func _ready() -> void:
	custom_minimum_size = Vector2(0, 130)
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	add_child(view)
	view.add_child(_create_camera())
	view.add_child(_blade)
	var box := BoxMesh.new()
	box.size = _blade_size
	var material := StandardMaterial3D.new()
	material.albedo_color = BLADE_COLOR
	material.emission_enabled = true
	material.emission = BLADE_COLOR * 0.4
	box.material = material
	_blade.mesh = box
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, 30, 0)
	view.add_child(light)


func _process(delta: float) -> void:
	_blade.rotate_x(TURN_SPEED * delta)


func _create_camera() -> Camera3D:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.size = VIEW_SIZE
	camera.position.z = 4.0
	return camera
