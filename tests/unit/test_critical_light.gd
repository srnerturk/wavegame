extends GutTest
## Now and then a swing bursts into light: twice as strong, with a blast around the first one it strikes.

const NEVER := 99

var inventory: Inventory
var dice: ScriptedRandom
var critical: CriticalLight
var fight: ArenaSession


func before_each() -> void:
	_begin([0])


func _begin(rolls: Array[int]) -> void:
	inventory = Inventory.new()
	dice = ScriptedRandom.new(rolls)
	critical = CriticalLight.new(inventory, dice)
	fight = ArenaSession.new(TestSwords.dawn(), inventory, FakeWalls.none(), critical)


func _own(id: StringName) -> void:
	inventory.add(ItemCatalog.find(id))


func _enter(id: int, place: Vector2, kind := EnemyCatalog.RUNNER) -> ArenaSession.Target:
	fight.add_enemy(id, EnemyCatalog.find(kind), 100.0)
	return ArenaSession.Target.new(id, place, 0.4)


func _swing() -> Swing:
	return fight.try_swing(Vector2.ZERO, Vector2.RIGHT)


func test_five_swings_in_a_hundred_are_critical() -> void:
	assert_eq(critical.percent(1), 5)
	_begin([4])
	assert_true(_swing().is_critical)
	_begin([5])
	assert_false(_swing().is_critical)


func test_sharp_light_adds_ten() -> void:
	_own(ItemCatalog.SHARP_LIGHT)
	assert_eq(critical.percent(1), 15)


func test_rising_light_grows_with_the_combo() -> void:
	_own(ItemCatalog.RISING_LIGHT)
	assert_eq(critical.percent(1), 5)
	assert_between(critical.percent(5), 10, 20)
	assert_eq(critical.percent(Combo.MAX_MULTIPLIER), 25)


func test_the_chance_never_passes_its_limit() -> void:
	_own(ItemCatalog.SHARP_LIGHT)
	_own(ItemCatalog.RISING_LIGHT)
	assert_eq(critical.percent(Combo.MAX_MULTIPLIER), CriticalLight.MOST_PERCENT)


func test_a_critical_swing_hits_twice_as_hard() -> void:
	var report := fight.strike(_swing(), [_enter(1, Vector2(2, 0))])
	assert_true(report.is_critical)
	assert_eq(report.hits.size(), 1, "the blast spares the one who has just taken the blow")
	assert_eq(report.hits[0].damage, 20)


func test_its_blast_hurts_whoever_stands_close() -> void:
	var first := _enter(1, Vector2(1, 0))
	var out_of_reach_of_the_blade := _enter(2, Vector2(0.4, 1.6))
	var far := _enter(3, Vector2(-6, 0))
	var report := fight.strike(_swing(), [first, out_of_reach_of_the_blade, far])
	assert_eq(report.blasts.size(), 1)
	assert_eq(report.blasts[0].center, first.position)
	assert_eq(report.hits.size(), 2)
	assert_eq(report.hits[1].enemy_id, 2)
	assert_eq(report.hits[1].source, StrikeReport.Source.BLAST)
	assert_eq(report.hits[1].damage, CriticalLight.BLAST_DAMAGE)


func test_a_miss_is_not_critical() -> void:
	var report := fight.strike(_swing(), [_enter(1, Vector2(-5, 0))])
	assert_false(report.is_critical)
	assert_eq(report.blasts.size(), 0)


func test_a_blow_on_a_shield_does_not_burst() -> void:
	var target := _enter(1, Vector2(2, 0), EnemyCatalog.SHIELDBEARER)
	target.facing = Vector2.LEFT
	var report := fight.strike(_swing(), [target])
	assert_true(report.hits[0].blocked)
	assert_false(report.is_critical)


func test_glare_widens_the_blast_by_half_its_area() -> void:
	var usual := critical.blast_radius
	_own(ItemCatalog.GLARE)
	assert_almost_eq(critical.blast_radius, usual * sqrt(1.5), 0.001)


func test_an_echo_is_not_critical() -> void:
	assert_false(_swing().echoed().is_critical)


func test_added_beams_keep_it_critical() -> void:
	assert_true(_swing().with_added([]).is_critical)


func test_without_dice_nothing_is_critical() -> void:
	fight = ArenaSession.new(TestSwords.dawn(), inventory, FakeWalls.none())
	assert_false(_swing().is_critical)


func test_blind_spot_makes_the_first_swing_after_a_dash_sure() -> void:
	_begin([NEVER])
	_own(ItemCatalog.BLIND_SPOT)
	critical.dash_began()
	assert_true(critical.strikes(1))
	assert_false(critical.strikes(1), "only the first one")


func test_blind_spot_fades() -> void:
	_begin([NEVER])
	_own(ItemCatalog.BLIND_SPOT)
	critical.dash_began()
	critical.tick(CriticalLight.BLIND_SPOT_SECONDS + 0.1)
	assert_false(critical.strikes(1))


func test_a_dash_alone_promises_nothing() -> void:
	_begin([NEVER])
	critical.dash_began()
	assert_false(critical.strikes(1))
