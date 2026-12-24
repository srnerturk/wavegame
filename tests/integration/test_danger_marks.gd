extends GutTest
## The mark on the floor covers exactly the ground that is about to hurt, from its first moment.

const RINGS := {"runner": 1.2, "swarmling": 1.0, "shieldbearer": 1.5, "frozen_soldier": 1.4, "bomber": Bomber.BLAST_RADIUS}

var prey: Node3D


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func _size_of(mark: DangerMark) -> Vector2:
	var size := mark.get_aabb().size * mark.global_basis.get_scale()
	return Vector2(size.x, size.z)


func _charging(kind: String) -> Enemy:
	var enemy: Enemy = load("res://game/enemies/%s.tscn" % kind).instantiate()
	enemy.prey = prey
	enemy.position = Vector3(0.9, 0.0, 0.0)
	add_child_autofree(enemy)
	return enemy


func test_an_attack_shows_its_whole_reach_at_once(kind: String = use_parameters(RINGS.keys())) -> void:
	var mark: DangerMark = _charging(kind).get_node("Warning")
	assert_false(mark.visible)
	assert_true(await wait_until(func() -> bool: return mark.visible, 2.0), kind)
	assert_lt(mark.progress, 0.5)
	assert_almost_eq(_size_of(mark), Vector2.ONE * RINGS[kind] * 2.0, Vector2.ONE * 0.01)


func test_the_mark_fills_up_until_the_blow_lands() -> void:
	var enemy := _charging("runner")
	var mark: DangerMark = enemy.get_node("Warning")
	watch_signals(enemy)
	await wait_until(func() -> bool: return mark.visible and mark.progress > 0.6, 2.0)
	assert_signal_not_emitted(enemy, "struck_prey")
	await wait_for_signal(enemy.struck_prey, 1.0)
	assert_almost_eq(mark.progress, 1.0, 0.01)
	assert_false(mark.visible)


func test_burning_ground_is_marked_to_its_edge() -> void:
	var patch: FirePatch = load("res://game/enemies/fire_patch.tscn").instantiate()
	patch.prey = prey
	add_child_autofree(patch)
	assert_almost_eq(
		_size_of(patch.get_node("Warning")), Vector2.ONE * FirePatch.RADIUS * 2.0, Vector2.ONE * 0.01
	)


func test_a_trap_is_marked_where_it_strikes(kind: String = use_parameters(["spikes", "flame_jet"])) -> void:
	var trap: TimedHazard = load("res://game/hazards/%s.tscn" % kind).instantiate()
	trap.closed_seconds = 0.1
	trap.warning_seconds = 0.4
	add_child_autofree(trap)
	var mark: DangerMark = trap.get_node("Warning")
	var zone: CollisionShape3D = trap.get_node("Zone")
	assert_false(mark.visible)
	assert_true(await wait_until(func() -> bool: return mark.visible, 1.0))
	assert_lt(mark.progress, 0.6)
	var area := (zone.shape as BoxShape3D).size
	assert_almost_eq(_size_of(mark), Vector2(area.x, area.z), Vector2.ONE * 0.01)
	assert_almost_eq(mark.position.x, zone.position.x, 0.01)
	await wait_seconds(0.5)
	assert_almost_eq(mark.progress, 1.0, 0.01)


## A mark on the floor is under the feet of those who stand on it, never drawn over them.
func test_bodies_stand_on_the_mark() -> void:
	var mark: DangerMark = autofree(DangerMark.new())
	var code := (mark.material_override as ShaderMaterial).shader.code
	assert_false(code.contains("depth_test_disabled"))
	assert_gt((mark.material_override as ShaderMaterial).render_priority, 0)


func test_an_enemy_comes_out_of_a_seal_that_does_not_look_like_danger(
	kind: String = use_parameters(["runner", "swarmling", "archer", "bomber", "shieldbearer", "ember_mage"])
) -> void:
	var enemy := _charging(kind)
	var seal: SummoningSeal = enemy.get_node("Portal")
	assert_true(seal.visible)
	assert_gt(seal.size.x, enemy.body_radius * 2.0)
	var light: Color = (seal.material_override as ShaderMaterial).get_shader_parameter("ember")
	assert_gt(light.b, light.r)
	await wait_seconds(Enemy.EMERGE_SECONDS + 0.1)
	assert_false(seal.visible)
