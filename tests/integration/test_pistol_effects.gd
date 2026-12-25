extends GutTest
## The light of the antique pistol. The rules say how far a bullet goes, and the picture ends there.

const SPAN := 6.0
const WIDTH := 0.4

var bearer: Player


func before_each() -> void:
	var camera := Camera3D.new()
	camera.current = true
	add_child_autofree(camera)
	bearer = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(bearer)
	bearer.set_active(false)


func _bullet(direction := Vector2.RIGHT, is_last := false) -> PlacedBeam:
	return PlacedBeam.new(LineBeam.new(SPAN, WIDTH, 7, is_last), Vector2.ZERO, direction)


func _ways(shot: PistolShot) -> Array[MeshInstance3D]:
	var ways: Array[MeshInstance3D] = []
	for mesh: MeshInstance3D in shot.find_children("*", "MeshInstance3D", false, false):
		if (mesh.material_override as ShaderMaterial).shader == PistolShot.TRACER:
			ways.append(mesh)
	return ways


func test_a_bullet_covers_exactly_what_the_rules_cover() -> void:
	var shot := PistolShot.create(_bullet(), 0)
	add_child_autofree(shot)
	var box := _ways(shot)[0].get_aabb()
	assert_almost_eq(box.position.x, 0.0, 0.001)
	assert_almost_eq(box.end.x, SPAN, 0.001)
	assert_almost_eq(box.size.z, WIDTH, 0.001)


func test_every_shot_is_over_in_time() -> void:
	var shots: Array[PistolShot] = [
		PistolShot.create(_bullet(), 0), PistolShot.create(_bullet(Vector2.RIGHT, true), 3),
		PistolShot.create(_bullet(), 1).as_critical(), PistolShot.create(_bullet(), 1, false),
		PistolShot.fan([_bullet(Vector2.RIGHT), _bullet(Vector2.UP), _bullet(Vector2.DOWN)], 2),
	]
	for shot in shots:
		add_child(shot)
		assert_eq(shot.find_children("*", "CollisionObject3D", true, false).size(), 0)
	await wait_seconds(PistolShot.SECONDS + 0.15)
	for index in shots.size():
		assert_false(is_instance_valid(shots[index]), "shot %d has ended" % index)


func test_a_fan_has_one_flash_and_a_way_for_each_bullet() -> void:
	var fan := PistolShot.fan([_bullet(Vector2.RIGHT), _bullet(Vector2.UP), _bullet(Vector2.DOWN)], 0)
	add_child_autofree(fan)
	assert_eq(_ways(fan).size(), 3)
	assert_lte(get_tree().get_node_count_in_group(BeamEffect.LIGHT_GROUP), 1)


func test_the_last_shot_is_heavier() -> void:
	var light := PistolShot.create(_bullet(), 0)
	var heavy := PistolShot.create(_bullet(Vector2.RIGHT, true), 0)
	add_child_autofree(light)
	add_child_autofree(heavy)
	assert_gt(_weight(heavy), _weight(light))


func _weight(shot: PistolShot) -> float:
	return (_ways(shot)[0].material_override as ShaderMaterial).get_shader_parameter("weight")


func test_the_glints_last_as_long_as_the_loading() -> void:
	var glints := ReloadGlints.create(bearer, 0.5)
	add_child(glints)
	await wait_seconds(0.4)
	assert_true(is_instance_valid(glints))
	await wait_seconds(0.1 + ReloadGlints.AFTERGLOW_SECONDS + 0.15)
	assert_false(is_instance_valid(glints))


func test_the_great_beam_stands_as_long_as_the_rules_say() -> void:
	var beam := LineBeam.new(20.0, 2.0, 30)
	var stage := Node3D.new()
	add_child_autofree(stage)
	var effect := SpecialEffect.create(&"antique_pistol", beam, bearer)
	assert_true(effect is MeridianEffect)
	stage.add_child(effect)
	await wait_process_frames(2)
	effect.release(PlacedBeam.new(beam, Vector2(2, 1), Vector2.RIGHT))
	assert_eq(effect.global_position, Vector3(2, 0, 1))
	assert_eq(effect.find_children("*", "CollisionObject3D", true, false).size(), 0)
	await wait_seconds(MeridianEffect.BEAM_SECONDS - 0.2)
	assert_true(is_instance_valid(effect))
	await wait_seconds(0.2 + MeridianEffect.AFTERGLOW_SECONDS + 0.15)
	assert_false(is_instance_valid(effect))
