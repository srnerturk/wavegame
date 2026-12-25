extends GutTest
## What strikes from where it stands turns red itself. A mark on the floor covers exactly the ground on which
## something else is about to fall.

const STRIKERS := ["runner", "swarmling", "shieldbearer", "frozen_soldier", "bomber", "snow_wolf", "hollow_armour", "stone_whelp", "ram_bearer"]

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


func test_who_is_about_to_strike_reddens(kind: String = use_parameters(STRIKERS)) -> void:
	var enemy := _charging(kind)
	assert_null(enemy.find_child("Warning"), "nothing is drawn below it")
	assert_eq(enemy._body.menace, 0.0)
	assert_true(await wait_until(func() -> bool: return enemy._body.menace > 0.0, 2.0), kind)
	assert_gte(enemy._body.menace, Enemy.FIRST_MENACE, "it is seen at once")
	assert_true(await wait_until(func() -> bool: return enemy._body.menace > 0.9, 2.0), "and grows until the blow")


func test_the_red_goes_once_the_blow_has_landed() -> void:
	var enemy := _charging("runner")
	watch_signals(enemy)
	await wait_until(func() -> bool: return enemy._body.menace > 0.7, 2.0)
	assert_signal_not_emitted(enemy, "struck_prey")
	await wait_for_signal(enemy.struck_prey, 1.0)
	assert_eq(enemy._body.menace, 0.0)


func test_a_slain_enemy_threatens_nobody() -> void:
	var enemy := _charging("runner")
	await wait_until(func() -> bool: return enemy._body.menace > 0.0, 2.0)
	var remains: CharacterModel = autofree(enemy.give_up_body())
	assert_eq(remains.menace, 0.0)


func test_burning_ground_is_marked_to_its_edge() -> void:
	var patch: FirePatch = load("res://game/enemies/fire_patch.tscn").instantiate()
	patch.prey = prey
	add_child_autofree(patch)
	assert_almost_eq(
		_size_of(patch.get_node("Warning")), Vector2.ONE * FirePatch.RADIUS * 2.0, Vector2.ONE * 0.01
	)


func test_a_trap_glows_itself_before_it_strikes(kind: String = use_parameters(["spikes", "flame_jet"])) -> void:
	var trap: TimedHazard = load("res://game/hazards/%s.tscn" % kind).instantiate()
	trap.closed_seconds = 0.6
	trap.warning_seconds = 0.4
	trap.open_seconds = 0.3
	add_child_autofree(trap)
	var heat: Heat = trap.get_node("Heat")
	assert_null(trap.find_child("Warning"), "nothing is drawn on the floor")
	assert_eq(heat.share, 0.0)
	assert_true(await wait_until(func() -> bool: return heat.share > 0.0, 1.0))
	assert_gte(heat.share, Heat.FIRST_SHARE, "it is seen at once")
	assert_eq(trap.phase, HazardCycle.Phase.WARNING)
	await wait_until(func() -> bool: return trap.phase == HazardCycle.Phase.OPEN, 1.0)
	assert_eq(heat.share, 1.0)
	await wait_until(func() -> bool: return trap.phase == HazardCycle.Phase.CLOSED, 1.0)
	assert_true(await wait_until(func() -> bool: return heat.share == 0.0, 0.5), "it cools down")


func test_the_mouth_of_a_flame_jet_lights_up() -> void:
	var trap: FlameJet = load("res://game/hazards/flame_jet.tscn").instantiate()
	add_child_autofree(trap)
	var heat: Heat = trap.get_node("Heat")
	heat.share = 0.0
	assert_false(heat.get_node("Light").visible)
	heat.share = 0.5
	assert_true(heat.get_node("Light").visible)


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
