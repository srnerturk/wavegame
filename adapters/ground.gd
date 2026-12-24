class_name Ground
## Converts between the 3D world and the ground plane the rules are written in.


static func to_plane(world: Vector3) -> Vector2:
	return Vector2(world.x, world.z)


static func to_world(plane: Vector2, height := 0.0) -> Vector3:
	return Vector3(plane.x, height, plane.y)
