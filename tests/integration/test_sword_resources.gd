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
	assert_eq([sword.beam.reach, sword.beam.damage, sword.seconds_per_swing], [3.2, 20, 1.0 / 0.9])
	assert_eq([sword.special.reach, sword.special.damage], [5.0, 80])
