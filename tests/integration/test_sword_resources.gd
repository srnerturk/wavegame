extends GutTest
## The content files carry the designed numbers.


func _load(id: String) -> Sword:
	return (load("res://content/swords/%s.tres" % id) as SwordResource).to_sword()


func test_dawn() -> void:
	var sword := _load("safak")
	assert_eq([sword.beam.reach, sword.beam.arc_degrees, sword.beam.damage], [4.0, 120.0, 10])
	assert_almost_eq(sword.seconds_per_swing, 0.4, 0.001)
	assert_true(sword.special is BurstBeam)
	assert_eq([sword.special.reach, sword.special.damage], [7.0, 40])


func test_spear() -> void:
	var sword := _load("mizrak_isigi")
	assert_eq([sword.beam.reach, sword.beam.width, sword.beam.damage], [9.0, 1.0, 14])
	assert_eq([sword.special.width, sword.special.damage], [3.0, 60])


func test_hammer() -> void:
	var sword := _load("gunes_cekici")
	assert_true(sword.beam is BurstBeam)
	assert_eq([sword.beam.reach, sword.beam.damage, sword.seconds_per_swing], [4.0, 26, 1.0 / 0.9])
	assert_eq([sword.special.reach, sword.special.damage], [5.0, 80])


func test_daggers() -> void:
	var sword := _load("ikiz_hancer")
	assert_true(sword.beam is TwinBeam)
	assert_lt(sword.seconds_per_swing, _load("safak").seconds_per_swing / 1.5, "very fast")
	assert_lt(sword.beam.reach, _load("safak").beam.reach, "but short")
	for tenth in range(1, 35):
		assert_true(sword.beam.covers(Vector2.ZERO, Vector2.RIGHT, Vector2(tenth / 10.0, 0), 0.3),
			"whoever is aimed at is hit, even %.1f m away" % (tenth / 10.0))
	assert_true(sword.special is BurstBeam)


func test_whip() -> void:
	var sword := _load("isik_kamcisi")
	assert_true(sword.beam is WhipBeam)
	assert_between(sword.beam.reach, 6.0, 8.0)
	assert_gte(sword.beam.damage, EnemyCatalog.find(EnemyCatalog.PAGE_CREATURE).health, "one blow for one of the crowd")
	assert_true(sword.special is BurstBeam)


## They come in crowds, and a thin beam strikes few of them at a time.
func test_a_thin_weapon_breaks_hollow_armour_at_the_first_blow(
	file: String = use_parameters(["mizrak_isigi", "isik_kamcisi", "antik_tabanca"])
) -> void:
	assert_gte(_load(file).beam.damage, EnemyCatalog.find(EnemyCatalog.HOLLOW_ARMOUR).health)


func test_the_whip_is_carried_as_a_living_chain() -> void:
	var whip: SwordResource = load("res://content/swords/isik_kamcisi.tres")
	var held: Node = autofree(whip.carried_model().instantiate())
	assert_not_null(held.get_node_or_null("Lash") as ChainLash)
	var dawn: SwordResource = load("res://content/swords/safak.tres")
	assert_eq(dawn.carried_model(), dawn.model)
