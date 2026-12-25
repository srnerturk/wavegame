class_name ReliefMap
## Tells the shaders how large the room is and how high its floor lies.
## See ground.gdshaderinc.

const PIXELS_PER_METRE := 10.0


static func publish(relief: Relief, size: Vector2) -> void:
	RenderingServer.global_shader_parameter_set(&"room_size", size)
	# Without a size the shaders leave everything where it is.
	if relief.is_flat:
		RenderingServer.global_shader_parameter_set(&"relief_size", Vector2.ZERO)
		return
	RenderingServer.global_shader_parameter_set(
		&"relief_map", ImageTexture.create_from_image(draw(relief, size)))
	RenderingServer.global_shader_parameter_set(&"relief_size", size)


static func draw(relief: Relief, size: Vector2) -> Image:
	var pixels := Vector2i(size * PIXELS_PER_METRE)
	var map := Image.create_empty(pixels.x, pixels.y, false, Image.FORMAT_RF)
	for y in pixels.y:
		for x in pixels.x:
			var place := (Vector2(x, y) + Vector2.ONE / 2.0) / PIXELS_PER_METRE - size / 2.0
			map.set_pixel(x, y, Color(relief.height_at(place), 0.0, 0.0))
	return map
