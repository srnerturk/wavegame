extends GutTest
## The twin blades reach two ways at once, and the whip bites with its tip.

const RADIUS := 0.4

var twin := TwinBeam.new(4.0, 0.6, 60.0, 8)
var whip := WhipBeam.new(6.5, 60.0, 10)


func _covers(beam: Beam, degrees: float, distance: float) -> bool:
	return beam.covers(
		Vector2.ZERO, Vector2.RIGHT, Vector2.from_angle(deg_to_rad(degrees)) * distance, RADIUS)


func _damage(beam: Beam, distance: float) -> int:
	return beam.damage_to(Vector2.ZERO, Vector2(distance, 0), RADIUS)


func test_twin_blades_cover_both_sides_and_leave_a_gap_ahead() -> void:
	assert_true(_covers(twin, 30.0, 3.5))
	assert_true(_covers(twin, -30.0, 3.5))
	assert_false(_covers(twin, 0.0, 3.5), "between the blades")
	assert_true(_covers(twin, 0.0, 1.0), "close by they are one")


func test_twin_blades_grow_like_lines() -> void:
	var grown: TwinBeam = twin.widened(2.0).lengthened(1.5).as_finisher()
	assert_eq([grown.width, grown.reach, grown.spread_degrees], [1.2, 6.0, 60.0])
	assert_true(grown.is_finisher)
	assert_eq(twin.halved().damage, 4)


func test_twin_blades_fork_and_come_back_from_a_wall() -> void:
	assert_eq(twin.forked(Vector2.ZERO, Vector2.RIGHT).size(), 2)
	var back := twin.reflected(
		Vector2.ZERO, Vector2.RIGHT, FakeWalls.at(Vector2(2, 0), Vector2.LEFT))
	assert_eq(back.origin, Vector2(2, 0))
	assert_eq(back.beam.damage, 4)


func test_the_tip_of_the_whip_strikes_twice_as_hard() -> void:
	assert_eq(_damage(whip, 3.0), 10)
	assert_eq(_damage(whip, 6.0), 20)
	assert_eq(_damage(ArcBeam.new(6.5, 60.0, 10), 6.0), 10)


func test_a_whip_stays_a_whip_whatever_changes_it() -> void:
	var changed := whip.widened(1.5).lengthened(2.0).with_damage(20).as_finisher()
	assert_true(changed is WhipBeam)
	assert_eq(_damage(changed, 12.5), 40)
	assert_almost_eq((changed as ArcBeam).arc_degrees, 90.0, 0.01)


func test_the_rules_count_the_tip() -> void:
	var fight := ArenaSession.new(TestSwords.dawn(), Inventory.new(), FakeWalls.none())
	for id in 2:
		fight.add_enemy(id, EnemyCatalog.find(EnemyCatalog.SHIELDBEARER))
	var report := fight.strike(Swing.special(whip, Vector2.ZERO, Vector2.RIGHT), [
		ArenaSession.Target.new(0, Vector2(2, 0), RADIUS, Vector2.RIGHT),
		ArenaSession.Target.new(1, Vector2(6, 0), RADIUS, Vector2.RIGHT)])
	assert_eq(report.hits.map(func(hit: StrikeReport.Hit) -> int: return hit.damage), [10, 20])
