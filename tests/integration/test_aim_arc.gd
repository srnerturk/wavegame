extends GutTest
## A faint light on the ground shows where the knight will strike.

var player: Player


func before_each() -> void:
	var camera := Camera3D.new()
	camera.position.y = 10.0
	camera.rotation_degrees.x = -90.0
	add_child_autofree(camera)
	player = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(player)


func after_each() -> void:
	Pointer.is_aiming = false


func _arc() -> AimArc:
	return player.find_children("*", "AimArc", true, false)[0]


func test_it_opens_the_way_the_knight_aims() -> void:
	for way: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2(-1, -1).normalized()]:
		player.aim = way
		var ahead := Ground.to_plane(_arc().global_basis.x)
		assert_almost_eq(ahead, way, Vector2.ONE * 0.001)


func test_it_rests_while_the_knight_does() -> void:
	player.set_active(false)
	assert_false(_arc().visible)
	player.set_active(true)
	assert_true(_arc().visible)


func test_it_stays_under_every_warning() -> void:
	var warning: Material = load("res://game/feedback/danger_mark.tres")
	assert_lt((_arc().material_override as Material).render_priority, warning.render_priority)
