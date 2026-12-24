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
	var beam := Beam.new(4.0, 120.0, 10, false)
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
	var finisher := Swing.single(Beam.new(4.0, 180.0, 15, true), Vector2.ZERO, Vector2.RIGHT)
	assert_true(inventory.shape(finisher, FakeWalls.none()).is_finisher)
