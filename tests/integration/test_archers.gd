extends GutTest
## Where an arrow will go is told by the archer itself: it reddens, holds its turn, and an ember gathers at the tip.

const KINDS := ["archer", "rampart_archer"]

var prey: Node3D


func before_each() -> void:
	prey = Node3D.new()
	prey.position = Vector3(6.0, 0.0, 0.0)
	add_child_autofree(prey)


func _aiming(kind: String) -> Archer:
	var archer: Archer = load("res://game/enemies/%s.tscn" % kind).instantiate()
	archer.prey = prey
	add_child_autofree(archer)
	assert_true(await wait_until(func() -> bool: return archer._aim_seconds > 0.0, 2.0))
	return archer


func test_nothing_is_drawn_on_the_floor(kind: String = use_parameters(KINDS)) -> void:
	var archer := await _aiming(kind)
	assert_eq(archer.find_children("*", "DangerMark", true, false).size(), 0)


func test_the_archer_and_its_bow_redden_until_the_shot(kind: String = use_parameters(KINDS)) -> void:
	var archer := await _aiming(kind)
	assert_gte(archer._body.menace, Enemy.FIRST_MENACE)
	assert_true(await wait_until(func() -> bool: return archer._body.menace > 0.9, 1.0))
	assert_true(await wait_until(func() -> bool: return archer._aim_seconds <= 0.0, 0.5))
	assert_eq(archer._body.menace, 0.0)


func test_an_ember_gathers_where_the_arrow_points(kind: String = use_parameters(KINDS)) -> void:
	var archer := await _aiming(kind)
	var ember: ArrowEmber = archer.find_children("*", "ArrowEmber", true, false)[0]
	assert_true(ember.visible)
	await wait_until(func() -> bool: return archer._aim_seconds < 0.5, 1.0)
	var small := ember.share
	await wait_until(func() -> bool: return archer._aim_seconds < 0.1, 1.0)
	assert_gt(ember.share, small)
	var ahead := Ground.to_plane(ember.global_position - archer.global_position)
	assert_gt(ahead.dot(archer.facing), 0.4, "before the body")
	assert_lt(absf(ahead.angle_to(archer.facing)), 0.35, "on the way of the arrow")
	assert_true(await wait_until(func() -> bool: return not ember.visible, 0.5), "it leaves with the arrow")


func test_the_body_holds_its_turn_before_the_shot(kind: String = use_parameters(KINDS)) -> void:
	var archer := await _aiming(kind)
	await wait_until(func() -> bool: return archer._aim_seconds < Archer.LOCKED_SECONDS, 1.5)
	var held := archer.facing
	watch_signals(archer)
	prey.position = Vector3(0.0, 0.0, 6.0)
	await wait_for_signal(archer.threat_released, 1.0)
	var arrow: Arrow = get_signal_parameters(archer, "threat_released")[0]
	autofree(arrow)
	assert_almost_eq(arrow.direction, held, Vector2.ONE * 0.001)
	assert_gte(Archer.LOCKED_SECONDS, 0.4)


func test_the_warning_lasts_a_whole_second() -> void:
	assert_gte(Archer.AIM_SECONDS, 1.0)


func test_a_slain_archer_takes_its_ember_along() -> void:
	var archer := await _aiming("archer")
	var ember: ArrowEmber = archer.find_children("*", "ArrowEmber", true, false)[0]
	autofree(archer.give_up_body())
	assert_false(ember.visible)


func test_no_coat_of_colour_covers_the_light_of_the_ember(kind: String = use_parameters(KINDS)) -> void:
	var archer := await _aiming(kind)
	var star: MeshInstance3D = archer.find_children("*", "ArrowEmber", true, false)[0].get_child(0)
	assert_null(star.material_overlay, "a painted light is a red square")
	archer.freeze(1.0)
	assert_null(star.material_overlay)
