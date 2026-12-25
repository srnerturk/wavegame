extends GutTest
## Every enemy scene shows what its behaviour is doing.

const KINDS := ["runner", "swarmling", "archer", "bomber", "shieldbearer", "ember_mage", "frostling", "emberling", "frozen_soldier", "snow_wolf", "rampart_archer", "bell_ringer", "mirage", "page_creature", "hollow_armour", "stone_whelp", "ram_bearer", "chain_warden"]
## They wait for a blow or a noise of the knight before they strike: see test_library_enemies.gd.
const PATIENT_KINDS := ["scribe", "blind_librarian"]

var prey: Node3D


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func _enter(kind: String, distance: float) -> Enemy:
	var enemy: Enemy = load("res://game/enemies/%s.tscn" % kind).instantiate()
	enemy.prey = prey
	enemy.position = Vector3(distance, 0.0, 0.0)
	add_child_autofree(enemy)
	return enemy


func _body(enemy: Enemy) -> CharacterModel:
	return enemy.get_node("Body")


func test_attacks_with_its_body(kind: String = use_parameters(KINDS)) -> void:
	var enemy := _enter(kind, 0.9 if kind in ["runner", "swarmling", "bomber", "shieldbearer", "frostling", "emberling", "frozen_soldier", "snow_wolf", "mirage", "page_creature", "hollow_armour", "stone_whelp"] else 6.5)
	var body := _body(enemy)
	watch_signals(enemy)
	assert_true(await wait_until(func() -> bool: return body.is_playing(&"attack"), 6.0), kind)
	assert_signal_emit_count(enemy, "attack_started", 1, kind)


func test_a_push_does_not_cut_an_attack_short() -> void:
	var enemy := _enter("runner", 0.9)
	var body := _body(enemy)
	await wait_until(func() -> bool: return body.is_playing(&"attack"), 2.0)
	enemy.knock_back(Vector2.RIGHT)
	await wait_process_frames(2)
	assert_true(body.is_playing(&"attack"))


func test_a_broken_shield_leaves_the_hand() -> void:
	var enemy := _enter("shieldbearer", 8.0)
	await wait_process_frames(2)
	var held := func() -> int: return _body(enemy).find_children("*", "BoneAttachment3D", true, false).filter(
		func(hand: BoneAttachment3D) -> bool: return hand.bone_name == "hand.L" and hand.get_child_count() > 0).size()
	assert_eq(held.call(), 1)
	enemy.lose_shield()
	await wait_process_frames(2)
	assert_eq(held.call(), 0)


func test_the_remains_outlive_the_enemy_and_then_vanish() -> void:
	var enemy := _enter("runner", 6.0)
	await wait_process_frames(2)
	var remains := RemainsEffect.create(enemy.give_up_body(), Vector2.RIGHT, Color.CYAN)
	add_child(remains)
	enemy.queue_free()
	await wait_process_frames(3)
	assert_true(is_instance_valid(remains))
	assert_eq(remains.find_children("*", "CollisionObject3D", true, false).size(), 0)
	await wait_seconds(RemainsEffect.SECONDS + 0.2)
	assert_false(is_instance_valid(remains))


func test_a_blow_lights_up_whom_it_strikes() -> void:
	var enemy := _enter("runner", 6.0)
	await wait_process_frames(2)
	enemy.knock_back(Vector2.RIGHT)
	var mesh: MeshInstance3D = _body(enemy).find_children("*", "MeshInstance3D", true, false)[0]
	assert_eq(mesh.get_instance_shader_parameter("flash"), 1.0)


## A sunken rat cannot be seen, gets stuck behind pillars, and keeps the door shut.
func test_enemies_that_appear_on_one_spot_stay_on_the_floor(kind: String = use_parameters(KINDS + PATIENT_KINDS)) -> void:
	var crowd: Array[Enemy] = []
	for i in 4:
		crowd.append(_enter(kind, 8.0))
	for i in 60:
		await wait_physics_frames(1)
		for enemy in crowd:
			enemy.knock_back(Vector2.from_angle(i))
	for enemy in crowd:
		assert_almost_eq(enemy.global_position.y, 0.0, 0.01)
