class_name ElementPath
extends BoonEffect
## What a dash leaves on its way for a moment. Steps that follow each other melt into one path.

const WIDTH := 1.1
const SECONDS := 0.6
## Each step reaches this far into its neighbours, and fades out on the way.
const OVERLAP := 0.16
const FLAME_HEIGHT := 0.95
const SPINE_HEIGHT := 0.45
const BOLT_SECONDS := 0.34
const PER_METRE := 4.5

var _element: Boon.Element
var _step: Vector2


func _init(element: Boon.Element, step: Vector2) -> void:
	_element = element
	_step = step


func _ready() -> void:
	match _element:
		Boon.Element.FIRE:
			add_child(LightFlames.create(_spots(), FLAME_HEIGHT, SECONDS * 0.8))
			_mark_floor()
		Boon.Element.ICE:
			add_child(FrostSpines.create(_spots(), SPINE_HEIGHT, SECONDS * 0.5))
			_mark_floor()
		Boon.Element.SPARK:
			_run_bolt()
	_end_after(SECONDS)


func _spots() -> Array[Vector3]:
	var spots: Array[Vector3] = []
	var count := maxi(1, roundi(_step.length() * PER_METRE))
	for i in count:
		var along := _step * ((i + randf()) / count - 0.5)
		var place := along + _step.orthogonal().normalized() * WIDTH * randf_range(-0.4, 0.4)
		spots.append(Vector3(place.x, place.y, randf() * 0.06))
	return spots


func _mark_floor() -> void:
	var size := Vector2(_step.length() + OVERLAP * 2.0, WIDTH)
	var material := floor_material(size, _element)
	material.set_shader_parameter("softness", Vector2(OVERLAP * 2.0, 0.35))
	_lay(size, material, SpellEffect.FLOOR_HEIGHT)
	var tween := create_tween()
	SpecialEffect.tween_parameter(tween, material, &"grown", 0.4, 1.0, 0.08)
	SpecialEffect.tween_parameter(tween, material, &"fade", 0.0, 1.0, SECONDS - 0.08)


## It begins and ends in the middle, so that the next step takes it on.
func _run_bolt() -> void:
	var size := Vector2(_step.length(), WIDTH)
	var material := arcs_material(size, 2, BOLT_SECONDS)
	material.set_shader_parameter("is_bound", true)
	material.set_shader_parameter("rush", 0.1)
	_lay(size, material, 0.25)
	SpecialEffect.tween_parameter(create_tween(), material, &"seconds", 0.0, BOLT_SECONDS, BOLT_SECONDS)


func _lay(size: Vector2, material: ShaderMaterial, height: float) -> void:
	var plane := GroundPlane.new()
	plane.cover(size)
	_add_mesh(plane, material, height).rotation.y = -_step.angle()
