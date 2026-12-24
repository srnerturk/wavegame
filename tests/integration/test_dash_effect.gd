extends GutTest
## A dash leaves wind and pale images of the knight behind, and nothing that stays.

var bearer: Player


func before_each() -> void:
	var camera := Camera3D.new()
	camera.current = true
	add_child_autofree(camera)
	bearer = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(bearer)
	bearer.equip(Run.SWORDS[0])
	bearer.set_active(false)


func test_images_stay_where_the_knight_was() -> void:
	var effect := DashEffect.create(bearer, Vector2.RIGHT)
	add_child(effect)
	for step in 12:
		bearer.global_position.x += 0.3
		await wait_physics_frames(1)
	var images := effect.find_children("*", "Skeleton3D", true, false)
	assert_eq(images.size(), DashEffect.IMAGES)
	var places := images.map(func(image: Skeleton3D) -> float: return snappedf(image.global_position.x, 0.01))
	for index in range(1, places.size()):
		assert_gt(places[index], places[index - 1])
	assert_eq(effect.find_children("*", "CollisionObject3D", true, false).size(), 0)
	await wait_seconds(DashEffect.SECONDS + 0.2)
	assert_false(is_instance_valid(effect))


func test_an_image_carries_the_sword_but_does_not_move() -> void:
	var body: CharacterModel = bearer.get_node("Body")
	await wait_process_frames(2)
	var image: Skeleton3D = autofree(body.copy_pose())
	var original := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	assert_eq(
		image.find_children("*", "MeshInstance3D", true, false).size(),
		original.find_children("*", "MeshInstance3D", true, false).size())
	assert_eq(image.find_children("*", "SkeletonModifier3D", true, false).size(), 0)
