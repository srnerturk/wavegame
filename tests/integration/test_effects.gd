extends GutTest
## The feast for the eyes must never get in the way of the fight.

const LONGEST_SPECIAL := 1.5
const SWORDS := [&"dawn", &"spear", &"hammer"]
const TIER := 0

var bearer: Player


func before_each() -> void:
	var camera := Camera3D.new()
	camera.current = true
	add_child_autofree(camera)
	bearer = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(bearer)
	bearer.set_active(false)


func _beam_of(id: StringName) -> PlacedBeam:
	for sword in Run.SWORDS:
		if sword.id == id:
			return PlacedBeam.new(sword.to_sword().special, Vector2(2, 1), Vector2.RIGHT)
	return null


func _start(id: StringName) -> SpecialEffect:
	var effect := SpecialEffect.create(id, _beam_of(id).beam, bearer)
	add_child(effect)
	return effect


func _count(node: Node, kind: String) -> int:
	return node.find_children("*", kind, true, false).size()


func test_a_special_follows_its_bearer_until_it_is_released(id: StringName = use_parameters(SWORDS)) -> void:
	var effect: SpecialEffect = _start(id)
	bearer.global_position = Vector3(3, 0, -2)
	await wait_process_frames(2)
	assert_eq(effect.global_position, Vector3(3, 0, -2))
	effect.release(_beam_of(id))
	bearer.global_position = Vector3.ZERO
	await wait_process_frames(2)
	assert_eq(effect.global_position, Vector3(2, 0, 1))
	assert_eq(_count(effect, "CollisionObject3D"), 0)
	effect.queue_free()


func test_a_special_is_over_in_time(id: StringName = use_parameters(SWORDS)) -> void:
	assert_lte(Run.SPECIAL_WINDUP_SECONDS + SpecialEffect.SECONDS, LONGEST_SPECIAL)
	var effect: SpecialEffect = _start(id)
	effect.release(_beam_of(id))
	await wait_seconds(SpecialEffect.SECONDS + 0.15)
	assert_false(is_instance_valid(effect), id)


func test_a_special_ends_on_time_in_slow_motion() -> void:
	var effect: SpecialEffect = _start(&"dawn")
	effect.release(_beam_of(&"dawn"))
	Engine.time_scale = 0.2
	await wait_seconds((SpecialEffect.SECONDS + 0.2) * Engine.time_scale)
	Engine.time_scale = 1.0
	assert_false(is_instance_valid(effect))


func test_a_finisher_throws_up_more_dust() -> void:
	var beam := ArcBeam.new(4.0, 120.0, 10)
	assert_gt(LightDust.amount_for(beam.as_finisher(), false), 2 * LightDust.amount_for(beam, false))


func test_a_crowd_does_not_drown_in_sparks() -> void:
	for i in 40:
		var spark := SparkEffect.try_create(get_tree(), Vector2.RIGHT, Color.CYAN, false)
		if spark:
			add_child_autofree(spark)
	assert_between(get_tree().get_node_count_in_group(SparkEffect.GROUP), 5, SparkEffect.MOST)


func test_the_sword_lights_the_room_and_not_the_knight() -> void:
	var light: OmniLight3D = bearer.get_node("SwordLight")
	for mesh: MeshInstance3D in bearer.get_node("Body").find_children("*", "MeshInstance3D", true, false):
		assert_eq(mesh.layers & light.light_cull_mask, 0)
