class_name Parapet
extends Node3D
## A balustrade at the end of the floor, piece by piece. Its whole pieces are a wall. Where it is broken
## nobody walks through either, but whoever is thrown there falls. The deep lies towards its -Z.

const PIECE := 2.0
const WHOLE := "="
const GAP := "~"
const HEIGHT := 1.0
const THICKNESS := 0.5
const RAIL := preload("res://content/models/dungeon/palace_rail.glb")
const BROKEN := preload("res://content/models/dungeon/palace_broken.glb")
const POST := preload("res://content/models/dungeon/palace_post.glb")
const STUMP := preload("res://content/models/dungeon/palace_stump.glb")
const RIM := preload("res://game/rooms/broken_rim.gdshader")
const RIM_WIDTH := 0.7
const RIM_HEIGHT := 0.012
const RIM_PRIORITY := -2
const DUST_PER_PIECE := 7
const DUST_SECONDS := 1.8
const DUST_COLOR := Color(0.78, 0.74, 0.9, 0.55)

## One sign for each piece along its X: "=" is whole and "~" is broken.
@export var pieces := "===="

var _has_let_go := false


func _ready() -> void:
	for i in pieces.length():
		_place(RAIL if _is_whole(i) else BROKEN, _middle_of(i, 1))
	for i in pieces.length() + 1:
		_place_post(i)
	var begin := 0
	while begin < pieces.length():
		var count := 1
		while begin + count < pieces.length() and pieces[begin + count] == pieces[begin]:
			count += 1
		_close(begin, count)
		if not _is_whole(begin):
			_show_break(begin, count)
		begin += count


func gaps() -> Array[BrokenEdges.Gap]:
	var found: Array[BrokenEdges.Gap] = []
	if _has_let_go:
		return found
	var outward := Ground.to_plane(-global_basis.z).normalized()
	for i in pieces.length():
		if not _is_whole(i):
			found.append(BrokenEdges.Gap.new(
				Ground.to_plane(to_global(Vector3.RIGHT * _middle_of(i, 1))), outward, PIECE))
	return found


## It falls with the floor it stood on. From now on it is only seen.
func let_go() -> void:
	_has_let_go = true
	for body in find_children("*", "StaticBody3D", false, false):
		body.free()


## Beyond both ends another wall goes on.
func _is_whole(index: int) -> bool:
	return index < 0 or index >= pieces.length() or pieces[index] == WHOLE


func _middle_of(begin: int, count: int) -> float:
	return (begin + (count - pieces.length()) / 2.0) * PIECE


func _place_post(index: int) -> void:
	var is_gap_ahead := not _is_whole(index)
	var is_gap_behind := not _is_whole(index - 1)
	if is_gap_ahead and is_gap_behind:
		return
	var post := _place(STUMP if is_gap_ahead or is_gap_behind else POST, _middle_of(index, 0))
	if is_gap_behind:
		post.scale.x = -1.0


func _place(model: PackedScene, x: float) -> Node3D:
	var part: Node3D = model.instantiate()
	part.position.x = x
	add_child(part)
	ToonLook.dress(part)
	return part


func _close(begin: int, count: int) -> void:
	var box := BoxShape3D.new()
	box.size = Vector3(count * PIECE, HEIGHT, THICKNESS)
	var shape := CollisionShape3D.new()
	shape.shape = box
	var body := StaticBody3D.new()
	body.collision_layer = Room.WALL_LAYER if _is_whole(begin) else Room.BROKEN_LAYER
	body.collision_mask = 0
	body.position = Vector3(_middle_of(begin, count), HEIGHT / 2.0, -THICKNESS / 2.0)
	body.add_child(shape)
	add_child(body)


func _show_break(begin: int, count: int) -> void:
	var x := _middle_of(begin, count)
	var material := ShaderMaterial.new()
	material.shader = RIM
	material.render_priority = RIM_PRIORITY
	var plane := PlaneMesh.new()
	plane.size = Vector2(count * PIECE, RIM_WIDTH)
	plane.material = material
	var rim := MeshInstance3D.new()
	rim.mesh = plane
	rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rim.position = Vector3(x, RIM_HEIGHT, RIM_WIDTH / 2.0)
	add_child(rim)
	var dust := create_dust(count * PIECE, DUST_COLOR)
	dust.amount = DUST_PER_PIECE * count
	dust.position = Vector3(x, -0.1, -THICKNESS / 2.0)
	add_child(dust)


## Grains that keep trickling down from the torn stone.
static func create_dust(length: float, color: Color) -> CPUParticles3D:
	var grain := StandardMaterial3D.new()
	grain.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	grain.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	grain.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	grain.albedo_color = color
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 0.06
	quad.material = grain
	var dust := CPUParticles3D.new()
	dust.mesh = quad
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust.lifetime = DUST_SECONDS
	dust.preprocess = DUST_SECONDS
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(length / 2.0, 0.05, THICKNESS / 2.0)
	dust.direction = Vector3.DOWN
	dust.spread = 12.0
	dust.gravity = Vector3.DOWN * 2.2
	dust.initial_velocity_min = 0.1
	dust.initial_velocity_max = 0.4
	dust.scale_amount_min = 0.5
	return dust
