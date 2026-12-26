extends GutTest
## What the gifts of the candle maker look like. They cover what the rules cover, and get in nobody's way.

const ELEMENTS := [Boon.Element.FIRE, Boon.Element.ICE, Boon.Element.SPARK]
const REACH := 3.0

var bearer: Player


func before_each() -> void:
	var camera := Camera3D.new()
	camera.current = true
	add_child_autofree(camera)
	bearer = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(bearer)
	bearer.equip(Run.SWORDS[0])
	bearer.set_active(false)


func _placed(beam: Beam) -> PlacedBeam:
	return PlacedBeam.new(beam, Vector2.ZERO, Vector2.UP)


func _all_of(element: Boon.Element) -> Array[BoonEffect]:
	return [
		BoonEffect.touch(element, false),
		BoonEffect.touch(element, true),
		BoonEffect.blade(element, _placed(ArcBeam.new(REACH, 120.0, 5, true))),
		BoonEffect.blade(element, _placed(LineBeam.new(8.0, 1.2, 5, true))),
		BoonEffect.blade(element, _placed(TwinBeam.new(REACH, 0.8, 40.0, 5, true))),
		BoonEffect.blade(element, _placed(BurstBeam.new(REACH, 5, true))),
		BoonEffect.path(element, Vector2.ZERO, Vector2(0.33, 0.0)),
		BoonEffect.blessing(Vector3(2, 1, 0), bearer, element),
	]


func _rare() -> Array[BoonEffect]:
	return [
		BoonEffect.leap(Vector2(3, 1)),
		BoonEffect.ember_heart(2.0),
		BoonEffect.still_snow(BoonCatalog.STILL_SNOW_REACH),
		BoonEffect.shadow_step(bearer, Vector3(3, 0, 0)),
		BoonEffect.crown_light(bearer),
		BoonEffect.blessing(Vector3(2, 1, 0), bearer),
	]


func _assert_over_in_time(effects: Array[BoonEffect]) -> void:
	for effect in effects:
		add_child(effect)
	await wait_physics_frames(2)
	for effect in effects:
		assert_eq(effect.find_children("*", "CollisionObject3D", true, false).size(), 0)
		assert_gt(effect.find_children("*", "GeometryInstance3D", true, false).size(), 0)
	await wait_seconds(BoonEffect.LONGEST_SECONDS)
	for index in effects.size():
		assert_false(is_instance_valid(effects[index]), "effect %d has ended" % index)


func test_every_element_is_over_in_time(element: Boon.Element = use_parameters(ELEMENTS)) -> void:
	await _assert_over_in_time(_all_of(element))


func test_every_rare_gift_is_over_in_time() -> void:
	await _assert_over_in_time(_rare())


func test_a_blade_stays_where_the_beam_strikes(element: Boon.Element = use_parameters(ELEMENTS)) -> void:
	var placed := _placed(LineBeam.new(8.0, 1.2, 5, true))
	for spot in ElementBlade.spots_in(placed.beam, placed.direction, 40):
		assert_true(placed.covers(Vector2(spot.x, spot.y), 0.0))
	var arc := _placed(ArcBeam.new(REACH, 120.0, 5, true))
	for spot in ElementBlade.spots_in(arc.beam, arc.direction, 40):
		assert_true(arc.covers(Vector2(spot.x, spot.y), 0.0))
	var blade := BoonEffect.blade(element, placed)
	add_child_autofree(blade)
	for sheet: MeshInstance3D in blade.find_children("*", "MeshInstance3D", false, false):
		var box := sheet.transform * sheet.get_aabb()
		assert_almost_eq(box.position.z, -8.0, 0.01)
		assert_almost_eq(box.size.x, 1.2, 0.01)


func test_the_snow_ends_exactly_at_its_reach() -> void:
	var snow := BoonEffect.still_snow(5.0)
	add_child_autofree(snow)
	var flake: MeshInstance3D = snow.find_children("*", "MeshInstance3D", false, false)[0]
	assert_almost_eq(flake.get_aabb().size.x, 10.0, 0.01)


func test_an_element_rides_on_thrown_light_and_goes_with_it(element: Boon.Element = use_parameters(ELEMENTS)) -> void:
	var carrier := Node3D.new()
	add_child(carrier)
	var flight := BoonEffect.flight(element)
	carrier.add_child(flight)
	await wait_seconds(0.5)
	assert_true(is_instance_valid(flight), "it burns as long as the light flies")
	carrier.free()
	assert_false(is_instance_valid(flight))


func test_a_crowd_does_not_drown_in_touches() -> void:
	for i in 40:
		add_child_autofree(BoonEffect.touch(Boon.Element.SPARK, false))
	assert_between(get_tree().get_node_count_in_group(ElementTouch.GROUP), 5, ElementTouch.MOST)


func test_the_lights_keep_to_the_limit_of_the_beams() -> void:
	for i in 20:
		add_child_autofree(BoonEffect.blade(Boon.Element.FIRE, _placed(BurstBeam.new(REACH, 5))))
	assert_lte(get_tree().get_node_count_in_group(BeamEffect.LIGHT_GROUP), BeamEffect.MAX_LIGHTS)


func test_the_shadow_snaps_back_to_the_knight() -> void:
	var shadow := BoonEffect.shadow_step(bearer, Vector3(3, 0, 0))
	add_child_autofree(shadow)
	assert_almost_eq(shadow.shade_place().distance_to(Vector3(3, 0, 0)), 0.0, 0.5)
	bearer.global_position = Vector3(0, 0, 2)
	await wait_seconds(ShadowStepEffect.SNAP_SECONDS + 0.1)
	assert_almost_eq(shadow.shade_place().distance_to(bearer.global_position), 0.0, 0.05)


func test_the_crown_stays_above_the_knight() -> void:
	var crown := BoonEffect.crown_light(bearer)
	add_child_autofree(crown)
	bearer.global_position = Vector3(4, 0, 1)
	await wait_process_frames(2)
	assert_eq(Ground.to_plane(crown.global_position), Vector2(4, 1))


## Red and orange belong to what hurts the knight.
func test_no_gift_has_the_colour_of_danger() -> void:
	for color: Color in BoonEffect.COLORS.values():
		assert_gt(color.b, 0.45)
