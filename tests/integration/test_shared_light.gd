extends GutTest
## Forty enemies, every boon and every item at once: the knight's light never drowns what threatens him.

const REACH := 3.5
const VEIL := preload("res://game/characters/menace_veil.tres")

var _effects: Array[Node] = []


func before_each() -> void:
	var camera := Camera3D.new()
	camera.current = true
	add_child_autofree(camera)


func after_each() -> void:
	for effect in _effects:
		if is_instance_valid(effect):
			effect.free()
	_effects.clear()


func _show(effect: Node) -> void:
	_effects.append(effect)
	add_child(effect)


func _arc(degrees := 120.0, origin := Vector2.ZERO) -> PlacedBeam:
	return PlacedBeam.new(ArcBeam.new(REACH, degrees, 5, true), origin, Vector2.RIGHT)


func _poured() -> float:
	return SharedLight.poured(get_tree())


## A critical finisher with forked beams and one from the wall, and everybody it struck bursts.
func _strike_with_everything() -> void:
	var beams: Array[PlacedBeam] = [_arc(), _arc(45.0), _arc(45.0), _arc(120.0, Vector2(3, 0))]
	for placed in beams:
		_show(BeamEffect.create(placed, 3, 1.0).as_critical())
	_show(BoonEffect.swing(Boon.Element.FIRE, Swing.new(beams), Relief.new()))
	_show(BlastEffect.create(1.6, BeamEffect.CRITICAL_RIM))
	for i in 40:
		_show(BlastEffect.create(2.0, BlastEffect.BLAST_COLOR))
		_show(BoonEffect.ember_heart(2.0))
		_show(BoonEffect.touch(Boon.Element.FIRE, true))
		var sparks := SparkEffect.try_create(get_tree(), Vector2.RIGHT, Color.CYAN, true)
		if sparks:
			_show(sparks)


func _strength(blast: BlastEffect) -> float:
	return (blast.material_override as ShaderMaterial).get_shader_parameter("strength")


func test_the_worst_moment_stays_within_the_shared_light() -> void:
	_strike_with_everything()
	assert_gt(_poured(), SharedLight.MOST * 0.6, "it is a feast all the same")
	assert_lt(_poured(), SharedLight.MOST * 1.6, "only the knight's own blows may go a little beyond")
	assert_lte(get_tree().get_node_count_in_group(BeamEffect.LIGHT_GROUP), BeamEffect.MAX_LIGHTS)


func test_a_blow_alone_shines_in_full() -> void:
	var blast := BlastEffect.create(2.0, Color.CYAN)
	_show(blast)
	assert_eq(_strength(blast), 1.0)


func test_who_comes_later_takes_less_and_the_last_ones_stay_away() -> void:
	var shares: Array[float] = []
	for i in 60:
		var blast := BlastEffect.create(2.0, Color.CYAN)
		_show(blast)
		if not blast.is_queued_for_deletion():
			shares.append(_strength(blast))
	assert_between(shares.size(), 8, 40)
	for i in range(1, shares.size()):
		assert_lt(shares[i], shares[i - 1])
	assert_lte(_poured(), SharedLight.MOST)


func test_the_room_is_free_again_when_the_light_is_gone() -> void:
	_strike_with_everything()
	await wait_seconds(1.2)
	assert_eq(_poured(), 0.0)


func test_the_light_of_a_beam_grows_with_its_area() -> void:
	assert_gt(SharedLight.of_beam(_arc(120.0).beam), 2.0 * SharedLight.of_beam(_arc(45.0).beam))
	assert_almost_eq(SharedLight.area_of(LineBeam.new(8.0, 1.5, 5)), 12.0, 0.01)
	assert_almost_eq(SharedLight.area_of(TwinBeam.new(4.0, 0.5, 40.0, 5)), 4.0, 0.01)


func test_what_hurts_the_knight_is_never_dimmed() -> void:
	_strike_with_everything()
	var before := _poured()
	var danger := BlastEffect.create(2.0, BlastEffect.DANGER_COLOR)
	_show(danger)
	_show(BeamEffect.create(_arc(), 0, 1.0).as_hostile())
	assert_eq(_strength(danger), 1.0)
	assert_eq(_poured(), before)


## Whatever the knight does: from gold over green and blue to rose, but never red or orange.
func test_no_light_of_the_knight_looks_like_danger() -> void:
	var colors: Array[Color] = [
		SpecialEffect.GOLD, SpecialEffect.DAWN, SpecialEffect.CYAN, SpecialEffect.ICE, BlastEffect.BLAST_COLOR,
		BeamEffect.CRITICAL_CORE, BeamEffect.CRITICAL_RIM, LightningEffect.COLOR, SoulLight.COLOR,
	]
	colors.append_array(BeamEffect.CORE_COLORS)
	colors.append_array(BeamEffect.RIM_COLORS)
	colors.append_array(BoonEffect.COLORS.values())
	colors.append_array(Keepsake.LIGHTS.values())
	for color in colors:
		var is_red_or_orange := color.s > 0.55 and (color.h < 0.1 or color.h > 0.95)
		assert_false(is_red_or_orange, str(color))


func _threatening(menace: float) -> CharacterModel:
	var enemy: Enemy = load("res://game/enemies/runner.tscn").instantiate()
	enemy.prey = autofree(Node3D.new())
	add_child(enemy.prey)
	enemy.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(enemy)
	enemy._body.menace = menace
	return enemy._body


func _overlays(body: Node3D) -> Array[Material]:
	var found: Array[Material] = []
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if mesh.material_overlay not in found:
			found.append(mesh.material_overlay)
	return found


func test_the_red_of_a_body_lies_over_all_light() -> void:
	assert_gt(VEIL.render_priority, DangerMark.MATERIAL.render_priority)
	var body := _threatening(0.4)
	assert_eq(_overlays(body), [VEIL] as Array[Material])
	body.menace = 0.0
	assert_null(_overlays(body)[0])


func test_the_glow_of_a_trap_lies_over_all_light() -> void:
	var trap: TimedHazard = load("res://game/hazards/spikes.tscn").instantiate()
	add_child_autofree(trap)
	var heat: Heat = trap.get_node("Heat")
	heat.share = 0.4
	assert_has(_overlays(heat.model), VEIL)
	heat.share = 0.0
	assert_does_not_have(_overlays(heat.model), VEIL)


func test_frost_does_not_hide_a_warning() -> void:
	var body := _threatening(0.4)
	BodyTint.lay_over(body, Color.CYAN)
	assert_eq(_overlays(body)[0].next_pass, VEIL)
	BodyTint.clear(body)
	assert_eq(_overlays(body), [VEIL] as Array[Material], "it goes on threatening when the frost is gone")
	body.menace = 0.0
	BodyTint.lay_over(body, Color.CYAN)
	BodyTint.warn(body, false)
	assert_ne(_overlays(body)[0], null, "the frost stays when the warning goes")


func test_every_beam_of_a_swing_carries_the_element() -> void:
	var swing := Swing.new([_arc(), _arc(45.0), _arc(45.0), _arc(120.0, Vector2(3, 0))])
	var dressed := BoonEffect.swing(Boon.Element.ICE, swing, Relief.new(), 0.05)
	_show(dressed)
	assert_eq(dressed.find_children("*", "ElementBlade", false, false).size(), 3, "the wall answers a little later")
	await wait_seconds(0.15)
	var blades := dressed.find_children("*", "ElementBlade", false, false)
	assert_eq(blades.size(), 4)
	assert_almost_eq((blades[3] as Node3D).global_position, Vector3(3, 0, 0), Vector3.ONE * 0.001)
	assert_lte(get_tree().get_node_count_in_group(BeamEffect.LIGHT_GROUP), 1, "one light is enough for all")
	await wait_seconds(ElementBlade.SECONDS + 0.1)
	assert_false(is_instance_valid(dressed))
