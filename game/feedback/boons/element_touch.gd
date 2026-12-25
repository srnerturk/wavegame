class_name ElementTouch
extends BoonEffect
## An enemy takes fire, frost or lightning. Short, because a whole crowd may be touched at once.

const GROUP := &"element_touches"
## A blow that touches more shows this many. The bodies themselves burn and freeze anyway.
const MOST := 12
const USUAL_RADIUS := 0.45
const SECONDS := 0.55
const FLAME_HEIGHT := 1.15
const SPINE_HEIGHT := 0.7
const BOLT_SECONDS := 0.24
const BOLT_SIZE := Vector2(1.7, 0.7)
const BOLT_THICKNESS := 0.022
const PAIRED_FACTOR := 1.25

var _element: Boon.Element
var _is_paired: bool
var _radius: float


func _init(element: Boon.Element, is_paired: bool, body_radius: float) -> void:
	_element = element
	_is_paired = is_paired
	_radius = body_radius


func _ready() -> void:
	if get_tree().get_node_count_in_group(GROUP) >= MOST:
		queue_free()
		return
	add_to_group(GROUP)
	match _element:
		Boon.Element.FIRE:
			add_child(LightFlames.create(_around(7 if _is_paired else 4), FLAME_HEIGHT * _factor(), SECONDS * 0.85))
		Boon.Element.ICE:
			add_child(FrostSpines.create(_around(10 if _is_paired else 6), SPINE_HEIGHT * _factor(), SECONDS * 0.5))
			_spread_frost()
		Boon.Element.SPARK:
			_strike_bolts(4 if _is_paired else 3)
	if _is_paired:
		_add_star(COLORS[_element], 1.6, Vector3.UP * 0.9)
	_end_after(SECONDS)


func _factor() -> float:
	return PAIRED_FACTOR if _is_paired else 1.0


func _around(count: int) -> Array[Vector3]:
	var spots: Array[Vector3] = []
	for i in count:
		var place := Vector2.from_angle(TAU * (i + randf() * 0.6) / count) * _radius * randf_range(0.6, 1.2)
		spots.append(Vector3(place.x, place.y, randf() * 0.08))
	return spots


func _spread_frost() -> void:
	var plane := GroundPlane.new()
	plane.cover(Vector2.ONE * _radius * 4.0 * _factor())
	var material := floor_material(plane.size, _element)
	material.set_shader_parameter("softness", plane.size * 0.4)
	_add_mesh(plane, material, SpellEffect.FLOOR_HEIGHT)
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, material, &"grown", 0.0, 1.0, SECONDS * 0.3)
	SpecialEffect.tween_parameter(tween, material, &"fade", 0.0, 1.0, SECONDS * 0.7)


## They climb around the body from the ground, and leave its middle to be seen.
func _strike_bolts(count: int) -> void:
	for i in count:
		var sheet := QuadMesh.new()
		sheet.size = BOLT_SIZE * _factor()
		var material := arcs_material(sheet.size, 2, BOLT_SECONDS)
		material.set_shader_parameter("stands_up", true)
		material.set_shader_parameter("is_bound", true)
		material.set_shader_parameter("turned", PI / 2.0 + randf_range(-0.4, 0.4))
		material.set_shader_parameter("thickness", BOLT_THICKNESS)
		var around := Vector2.from_angle(TAU * (i + randf() * 0.5) / count) * _radius
		_add_mesh(sheet, material).position = Ground.to_world(around, 0.85)
		SpecialEffect.tween_parameter(create_tween(), material, &"seconds", 0.0, BOLT_SECONDS, BOLT_SECONDS)
