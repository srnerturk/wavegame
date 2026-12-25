class_name Speaker
extends RefCounted
## Somebody who can say something, and how high above it the words appear.

var body: Node3D
var height: float


func _init(p_body: Node3D, p_height: float) -> void:
	body = p_body
	height = p_height


func is_here() -> bool:
	return is_instance_valid(body) and body.is_inside_tree()


## Which part of the bubble hangs left of the mouth, from 0 to 1.
func lean() -> float:
	return 0.5


func mouth_on(screen: Viewport) -> Vector2:
	return screen.get_camera_3d().unproject_position(body.global_position + Vector3.UP * height)
