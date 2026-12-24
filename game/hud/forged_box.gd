@tool
class_name ForgedBox
extends StyleBox
## A forged frame of any size: its corners keep their shape, only the middle stretches.
## The picture is sharper than it is shown.

const SHARPNESS := 2.0

@export var picture: Texture2D
## How much of each end keeps its shape, on the screen.
@export var ends := Vector2(64.0, 40.0)
@export var tint := Color.WHITE


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	var corner := ends * SHARPNESS
	RenderingServer.canvas_item_add_set_transform(
			to_canvas_item, Transform2D(0.0, Vector2.ONE / SHARPNESS, 0.0, rect.position))
	RenderingServer.canvas_item_add_nine_patch(
			to_canvas_item, Rect2(Vector2.ZERO, rect.size * SHARPNESS), Rect2(Vector2.ZERO, picture.get_size()),
			picture.get_rid(), corner, corner,
			RenderingServer.NINE_PATCH_STRETCH, RenderingServer.NINE_PATCH_STRETCH, true, tint)
	RenderingServer.canvas_item_add_set_transform(to_canvas_item, Transform2D.IDENTITY)
