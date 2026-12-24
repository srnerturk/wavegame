class_name SwordPreview
extends SubViewportContainer
## Shows the real sword slowly turning, in a small world of its own.

const HEIGHT := 170.0
const TURN_SPEED := 1.2
## All swords are shown at the same scale, so the spear looks as long as it is.
const VIEW_SIZE := 2.35
const PAIR_DISTANCE := 0.42
const TILT_DEGREES := -68.0
const SILHOUETTE := Color(0.13, 0.13, 0.22)
const AMBIENT := Color(0.55, 0.62, 0.95)

var _sword: Node3D
var _is_silhouette := false


static func create(sword: SwordResource) -> SwordPreview:
	var preview := SwordPreview.new()
	preview._sword = sword.model.instantiate()
	if sword.second_model:
		var second: Node3D = sword.second_model.instantiate()
		second.position.x = PAIR_DISTANCE
		preview._sword.add_child(second)
	return preview


func as_silhouette() -> SwordPreview:
	_is_silhouette = true
	return self


func _ready() -> void:
	custom_minimum_size = Vector2(0, HEIGHT)
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	add_child(view)
	view.add_child(_create_camera())
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, 30, 0)
	view.add_child(light)
	var tilted := Node3D.new()
	tilted.rotation_degrees.z = TILT_DEGREES
	view.add_child(tilted)
	tilted.add_child(_sword)
	ToonLook.dress(_sword)
	if _is_silhouette:
		_darken()
	_sword.position.y = -_middle_height()


func _process(delta: float) -> void:
	_sword.rotate_y(TURN_SPEED * delta)


func _darken() -> void:
	var shadow := StandardMaterial3D.new()
	shadow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.albedo_color = SILHOUETTE
	for mesh: MeshInstance3D in _sword.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = shadow


## Swords are held by the grip, but look best around their middle.
func _middle_height() -> float:
	var mesh: MeshInstance3D = _sword.find_children("*", "MeshInstance3D", true, false)[0]
	return mesh.get_aabb().get_center().y


func _create_camera() -> Camera3D:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.size = VIEW_SIZE
	camera.position.z = 4.0
	var environment := Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = AMBIENT
	environment.ambient_light_energy = 0.8
	camera.environment = environment
	return camera
