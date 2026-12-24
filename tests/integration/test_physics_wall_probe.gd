extends GutTest

var probe: PhysicsWallProbe


func before_each() -> void:
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1, 2, 10)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(5, 0, 0)
	add_child_autofree(wall)
	await wait_physics_frames(2)
	probe = PhysicsWallProbe.new(wall.get_world_3d())


func test_finds_the_wall_and_the_side_it_faces() -> void:
	var contact := probe.probe(Vector2.ZERO, Vector2.RIGHT, 10.0)
	assert_almost_eq(contact.point, Vector2(4.5, 0), Vector2.ONE * 0.01)
	assert_almost_eq(contact.normal, Vector2.LEFT, Vector2.ONE * 0.01)


func test_finds_nothing_out_of_reach_or_in_the_open() -> void:
	assert_null(probe.probe(Vector2.ZERO, Vector2.RIGHT, 4.0))
	assert_null(probe.probe(Vector2.ZERO, Vector2.LEFT, 10.0))


func test_finds_the_nearest_wall_in_any_direction() -> void:
	var contact := probe.nearest(Vector2(2, 1), 4.0)
	assert_almost_eq(contact.point, Vector2(4.5, 1), Vector2.ONE * 0.05)
	assert_almost_eq(contact.normal, Vector2.LEFT, Vector2.ONE * 0.01)
	assert_null(probe.nearest(Vector2(0, 0), 4.0))
