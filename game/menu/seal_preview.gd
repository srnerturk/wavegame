class_name SealPreview
extends SubViewportContainer
## The real warning of the game, filling up again and again, seen as it is seen in a room.

const PICTURE_SIZE := Vector2(150, 110)
const FILL_SECONDS := 1.3
const PAUSE_SECONDS := 0.5
const RADIUS := 1.0
const FLOOR := Color(0.1, 0.1, 0.13)

var _mark := DangerMark.new()


func _ready() -> void:
	custom_minimum_size = PICTURE_SIZE
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	add_child(view)
	view.add_child(_create_camera())
	view.add_child(_create_floor())
	view.add_child(_mark)
	_mark.position.y = DangerMark.HEIGHT
	_mark.cover_circle(RADIUS)
	var filling := create_tween().set_loops()
	filling.tween_callback(_mark.fill.bind(FILL_SECONDS))
	filling.tween_interval(FILL_SECONDS + PAUSE_SECONDS)


func _create_floor() -> MeshInstance3D:
	var disc := CylinderMesh.new()
	disc.top_radius = RADIUS * 1.25
	disc.bottom_radius = RADIUS * 1.25
	disc.height = 0.05
	var stone := StandardMaterial3D.new()
	stone.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stone.albedo_color = FLOOR
	disc.material = stone
	var ground := MeshInstance3D.new()
	ground.mesh = disc
	return ground


func _create_camera() -> Camera3D:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.size = RADIUS * 2.7
	camera.rotation_degrees.x = IsoCamera.PITCH_DEGREES
	camera.position = camera.basis.z * 6.0
	return camera
