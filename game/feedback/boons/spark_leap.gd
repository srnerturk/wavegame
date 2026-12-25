class_name SparkLeap
extends BoonEffect
## Lightning that leaps from one enemy to the next.

const SECONDS := 0.3
const WIDTH := 1.0
const HEIGHT := 0.8

var _span: Vector2


func _init(span: Vector2) -> void:
	_span = span


func _ready() -> void:
	var plane := GroundPlane.new()
	plane.cover(Vector2(_span.length(), WIDTH))
	plane.center_offset.x = _span.length() / 2.0
	var material := arcs_material(plane.size, 3, SECONDS)
	material.set_shader_parameter("is_bound", true)
	material.set_shader_parameter("thickness", 0.045)
	_add_mesh(plane, material, HEIGHT).rotation.y = -_span.angle()
	SpecialEffect.tween_parameter(create_tween(), material, &"seconds", 0.0, SECONDS, SECONDS)
	_add_star(SPARK, 1.4, Ground.to_world(_span, HEIGHT), SECONDS * 0.8)
	_end_after(SECONDS)
