class_name Speaker
extends RefCounted
## Somebody who can say something, and how high above it the words appear.

var body: Node3D
var height: float


func _init(p_body: Node3D, p_height: float) -> void:
	body = p_body
	height = p_height


func mouth() -> Vector3:
	return body.global_position + Vector3.UP * height
