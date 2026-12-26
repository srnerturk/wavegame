class_name BladeTrail
extends MeshInstance3D
## The light a blade leaves in the air where it has just been. The eye follows it when the blade is too fast.

const SHADER := preload("res://game/feedback/blade_trail.gdshader")
## How long the light stays in one place.
const LIFE_SECONDS := 0.13
## The part of the weapon that shines, from its grip to its tip.
const FROM_SHARE := 0.4
## Between two frames the blade moves on a curve.
const STEPS := 5

var _blade: Node3D
var _root := 0.0
var _tip := 0.0
var _glowing_seconds := 0.0
## The newest one last.
var _roots: Array[Vector3] = []
var _tips: Array[Vector3] = []
var _ages: Array[float] = []


func _init() -> void:
	mesh = ImmediateMesh.new()
	material_override = ShaderMaterial.new()
	(material_override as ShaderMaterial).shader = SHADER
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true


## A weapon without a stiff blade leaves none.
func follow(held: Node3D) -> void:
	var blades := held.find_children("*", "MeshInstance3D", true, false)
	_blade = blades[0] if blades else null
	_tip = (_blade as MeshInstance3D).get_aabb().end.y if _blade else 0.0
	_root = _tip * FROM_SHARE
	_forget()


## An edge that is a part of a body: it runs along the y axis of this place, from root to tip.
func follow_edge(place: Node3D, root: float, tip: float) -> void:
	_blade = place
	_root = root
	_tip = tip
	_forget()


func colour(edge: Color, body: Color) -> void:
	(material_override as ShaderMaterial).set_shader_parameter("edge_color", edge)
	(material_override as ShaderMaterial).set_shader_parameter("body_color", body)


func glow(seconds: float) -> void:
	_glowing_seconds = seconds


func _process(delta: float) -> void:
	global_transform = Transform3D.IDENTITY
	for i in _ages.size():
		_ages[i] += delta
	while _ages and _ages[0] > LIFE_SECONDS:
		_roots.pop_front()
		_tips.pop_front()
		_ages.pop_front()
	if _glowing_seconds > 0.0 and is_instance_valid(_blade):
		_glowing_seconds -= delta
		_roots.append(_blade.global_transform * Vector3(0.0, _root, 0.0))
		_tips.append(_blade.global_transform * Vector3(0.0, _tip, 0.0))
		_ages.append(0.0)
	_draw()


func _draw() -> void:
	var ribbon := mesh as ImmediateMesh
	ribbon.clear_surfaces()
	if _ages.size() < 2:
		return
	ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in _ages.size() - 1:
		for step in STEPS + (1 if i == _ages.size() - 2 else 0):
			var share := float(step) / STEPS
			var freshness := 1.0 - lerpf(_ages[i], _ages[i + 1], share) / LIFE_SECONDS
			ribbon.surface_set_uv(Vector2(freshness, 0.0))
			ribbon.surface_add_vertex(_between(_roots, i, share))
			ribbon.surface_set_uv(Vector2(freshness, 1.0))
			ribbon.surface_add_vertex(_between(_tips, i, share))
	ribbon.surface_end()


func _between(places: Array[Vector3], i: int, share: float) -> Vector3:
	var before := places[maxi(0, i - 1)]
	var after := places[mini(places.size() - 1, i + 2)]
	return places[i].cubic_interpolate(places[i + 1], before, after, share)


func _forget() -> void:
	_roots.clear()
	_tips.clear()
	_ages.clear()
