class_name DriftingPages
extends CPUParticles3D
## Loose pages that sink through a whole room. Few and dim, so that they never hide a warning.

const PAGES_PER_SQUARE_METRE := 0.07
const HEIGHT := 5.0
const SECONDS := 9.0
const PAGE_SIZE := Vector2(0.17, 0.23)
const PAGE_COLOR := Color(0.55, 0.6, 0.46)

@export var area := Vector2(24.0, 16.0)


func _ready() -> void:
	mesh = _page()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	amount = roundi(area.x * area.y * PAGES_PER_SQUARE_METRE)
	lifetime = SECONDS
	preprocess = SECONDS
	position.y = HEIGHT
	emission_shape = EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(area.x / 2.0, 0.6, area.y / 2.0)
	direction = Vector3(0.3, -1.0, 0.15)
	spread = 25.0
	gravity = Vector3.ZERO
	initial_velocity_min = 0.35
	initial_velocity_max = 0.6
	particle_flag_rotate_y = true
	angle_min = 0.0
	angle_max = 360.0
	angular_velocity_min = -50.0
	angular_velocity_max = 50.0
	scale_amount_min = 0.7
	scale_amount_max = 1.2
	emitting = true


static func _page() -> QuadMesh:
	var paper := StandardMaterial3D.new()
	paper.albedo_color = PAGE_COLOR
	paper.cull_mode = BaseMaterial3D.CULL_DISABLED
	var page := QuadMesh.new()
	page.size = PAGE_SIZE
	page.material = paper
	return page
