class_name Footing
extends RefCounted
## Lifts a body onto the ground it walks on. Its solid shape stays on the plane, where walls, edges
## and other bodies meet it whatever the height.

var relief := Relief.new()

var _body: Node3D
var _shape: Node3D
var _shape_height: float


func _init(body: Node3D, shape: Node3D) -> void:
	_body = body
	_shape = shape
	_shape_height = shape.position.y


func stand() -> void:
	var height := relief.height_at(Ground.to_plane(_body.global_position))
	if not is_equal_approx(_body.global_position.y, height):
		_body.global_position.y = height
	var shape_height := _shape_height - height
	if not is_equal_approx(_shape.position.y, shape_height):
		_shape.position.y = shape_height
