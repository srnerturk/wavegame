extends GutTest
## How items reshape a swing. The plain swing starts at the origin and points right.

const RADIUS := 0.4
const MIRROR := ItemCatalog.MIRROR_SHARD
const FORK := ItemCatalog.FORKED_LIGHT
const REACH := ItemCatalog.LONG_HORIZON

var inventory: Inventory


func before_each() -> void:
	inventory = Inventory.new()


func _own(ids: Array[StringName]) -> void:
	for id in ids:
		inventory.add(ItemCatalog.find(id))


func _shape(walls: WallProbe = FakeWalls.none()) -> Swing:
	var beam := ArcBeam.new(4.0, 120.0, 10, false)
	return inventory.shape(Swing.single(beam, Vector2.ZERO, Vector2.RIGHT), walls)


func _wall_ahead(distance: float) -> WallProbe:
	return FakeWalls.at(Vector2(distance, 0), Vector2.LEFT)


func test_without_items_a_swing_is_one_plain_beam() -> void:
	var swing := _shape(_wall_ahead(3.0))
	assert_eq(swing.beams.size(), 1)
	assert_eq(swing.beams[0].beam.reach, 4.0)
	assert_eq(swing.damage_to(Vector2(3, 0), RADIUS), 10)
	assert_eq(swing.damage_to(Vector2(-3, 0), RADIUS), 0)


func test_long_horizon_extends_reach() -> void:
	_own([REACH])
	assert_almost_eq(_shape().beams[0].beam.reach, 5.2, 0.001)


func test_long_horizon_takes_nothing_else_from_a_blow() -> void:
	_own([REACH])
	var beam := ArcBeam.new(4.0, 120.0, 10, false)
	var blow := Swing.new([PlacedBeam.new(beam, Vector2.ZERO, Vector2.RIGHT)], Swing.Kind.DASH, true)
	var shaped := inventory.shape(blow, FakeWalls.none())
	assert_eq(shaped.kind, Swing.Kind.DASH)
	assert_true(shaped.is_critical)


func test_forked_light_adds_half_damage_arcs_beside_the_beam() -> void:
	_own([FORK])
	var swing := _shape()
	assert_eq(swing.beams.size(), 3)
	for degrees: float in [80.0, -80.0]:
		assert_eq(swing.damage_to(Vector2.from_angle(deg_to_rad(degrees)) * 3.0, RADIUS), 5)
	assert_eq(swing.damage_to(Vector2.from_angle(deg_to_rad(115.0)) * 3.0, RADIUS), 0)


func test_mirror_shard_reflects_the_beam_off_a_wall() -> void:
	_own([MIRROR])
	var swing := _shape(_wall_ahead(3.0))
	assert_eq(swing.beams.size(), 2)
	var reflected := swing.beams[1]
	assert_almost_eq(reflected.origin.x, 3.0, 0.1)
	assert_almost_eq(reflected.direction, Vector2.LEFT, Vector2.ONE * 0.001)
	assert_eq(reflected.beam.arc_degrees, 120.0)
	assert_eq(swing.damage_to(Vector2(-0.8, 0), RADIUS), 5)


func test_mirror_shard_needs_a_wall_within_reach() -> void:
	_own([MIRROR])
	assert_eq(_shape(_wall_ahead(4.5)).beams.size(), 1)


func test_long_horizon_lets_the_mirror_reach_farther_walls() -> void:
	_own([MIRROR, REACH])
	var swing := _shape(_wall_ahead(5.0))
	assert_eq(swing.beams.size(), 2)
	assert_almost_eq(swing.beams[1].beam.reach, 5.2, 0.001)


func test_overlapping_beams_deal_only_the_highest_damage() -> void:
	_own([MIRROR])
	assert_eq(_shape(_wall_ahead(3.0)).damage_to(Vector2(2, 0), RADIUS), 10)


func test_the_order_of_purchase_does_not_matter() -> void:
	_own([MIRROR, FORK, REACH])
	var one := _shape(_wall_ahead(5.0))
	inventory = Inventory.new()
	_own([REACH, FORK, MIRROR])
	var other := _shape(_wall_ahead(5.0))
	assert_eq(one.beams.size(), 4)
	for i in 4:
		assert_eq(one.beams[i].beam.reach, other.beams[i].beam.reach)
		assert_eq(one.beams[i].direction, other.beams[i].direction)


func test_a_finisher_stays_a_finisher() -> void:
	_own([MIRROR, FORK, REACH])
	var finisher := Swing.single(ArcBeam.new(4.0, 180.0, 15, true), Vector2.ZERO, Vector2.RIGHT)
	assert_true(inventory.shape(finisher, FakeWalls.none()).is_finisher)


func _shape_beam(beam: Beam, walls: WallProbe = FakeWalls.none()) -> Swing:
	return inventory.shape(Swing.single(beam, Vector2.ZERO, Vector2.RIGHT), walls)


func test_a_mirrored_line_travels_only_its_remaining_reach() -> void:
	_own([MIRROR])
	var swing := _shape_beam(LineBeam.new(9.0, 1.0, 14), _wall_ahead(6.0))
	assert_eq(swing.beams.size(), 2)
	assert_almost_eq(swing.beams[1].beam.reach, 3.0, 0.001)
	assert_eq(swing.beams[1].beam.damage, 7)


func test_a_mirrored_burst_returns_as_an_arc_from_the_nearest_wall() -> void:
	_own([MIRROR])
	var swing := _shape_beam(BurstBeam.new(3.5, 24), FakeWalls.at(Vector2(0, 2), Vector2.UP))
	assert_eq(swing.beams.size(), 2)
	assert_almost_eq(swing.beams[1].origin, Vector2(0, 2), Vector2.ONE * 0.001)
	assert_eq(swing.beams[1].direction, Vector2.UP)
	assert_eq(swing.beams[1].beam.arc_degrees, 120.0)


func test_a_forked_line_splits_to_both_sides() -> void:
	_own([FORK])
	var swing := _shape_beam(LineBeam.new(9.0, 1.0, 14))
	assert_eq(swing.beams.size(), 3)
	assert_eq(swing.damage_to(Vector2.from_angle(deg_to_rad(20)) * 6.0, RADIUS), 7)


func test_a_forked_burst_gains_an_outer_ring() -> void:
	_own([FORK])
	var swing := _shape_beam(BurstBeam.new(3.5, 24))
	assert_eq(swing.damage_to(Vector2(2, 0), RADIUS), 24)
	assert_eq(swing.damage_to(Vector2(-4.7, 0), RADIUS), 12)


func test_brittle_ice_is_offered_only_to_owners_of_the_ice_core() -> void:
	var count := ItemCatalog.all().size()
	assert_eq(count, 25)
	assert_false(_offered_ids().has(ItemCatalog.BRITTLE_ICE))
	_own([ItemCatalog.ICE_CORE])
	assert_true(_offered_ids().has(ItemCatalog.BRITTLE_ICE))


func _offered_ids() -> Array:
	return ItemCatalog.pick_unowned(ItemCatalog.all(), inventory, 100, ScriptedRandom.new()).map(
		func(item: Item) -> StringName: return item.id)
