extends GutTest
## Which sounds a strike makes.


func _report(kills: int, survivors: int = 0) -> StrikeReport:
	var report := StrikeReport.new()
	for index in kills + survivors:
		var hit := StrikeReport.Hit.new()
		hit.source = StrikeReport.Source.BEAM
		hit.died = index < kills
		report.hits.append(hit)
	return report


func test_a_beam_that_wounds_is_heard() -> void:
	assert_true(StrikeSounds.is_hit_heard(_report(0, 2)))


func test_a_miss_is_silent() -> void:
	assert_false(StrikeSounds.is_hit_heard(_report(0)))


func test_a_blocked_beam_does_not_sound_like_a_wound() -> void:
	var report := _report(0, 1)
	report.hits[0].blocked = true
	assert_false(StrikeSounds.is_hit_heard(report))


func test_no_death_no_sound() -> void:
	assert_eq(StrikeSounds.deaths(_report(0, 5)), [])


func test_a_few_deaths_are_heard_one_by_one() -> void:
	assert_eq(StrikeSounds.deaths(_report(1, 1)), [&"enemy_death"])
	assert_eq(StrikeSounds.deaths(_report(3)), [&"enemy_death", &"enemy_death", &"enemy_death"])


func test_many_deaths_become_one_great_shatter() -> void:
	assert_eq(StrikeSounds.deaths(_report(4)), [&"enemy_death_crowd"])
	assert_eq(StrikeSounds.deaths(_report(12)), [&"enemy_death_crowd"])


func test_whoever_falls_over_the_edge_cries_instead_of_breaking() -> void:
	var report := _report(2)
	report.hits[0].fell = true
	assert_eq(StrikeSounds.deaths(report), [&"edge_fall", &"enemy_death"])


func test_whoever_holds_on_to_the_edge_is_heard() -> void:
	var report := StrikeReport.new()
	assert_does_not_have(StrikeSounds.aftermath(report), StrikeSounds.CLING)
	report.clung = [7]
	assert_has(StrikeSounds.aftermath(report), StrikeSounds.CLING)


func test_a_bigger_crowd_is_louder_up_to_a_limit() -> void:
	assert_eq(StrikeSounds.crowd_boost_db(4), 0.0)
	assert_between(StrikeSounds.crowd_boost_db(8), 0.5, 3.5)
	assert_eq(StrikeSounds.crowd_boost_db(40), StrikeSounds.MOST_CROWD_BOOST_DB)


func test_hits_rise_by_a_semitone_with_every_combo_tier() -> void:
	assert_eq(StrikeSounds.hit_pitch(0), 1.0)
	assert_almost_eq(StrikeSounds.hit_pitch(1), 1.0595, 0.001)
	assert_eq(StrikeSounds.hit_pitch(9), StrikeSounds.hit_pitch(StrikeSounds.MOST_SEMITONES))


func _swing(kind: Swing.Kind, is_finisher: bool = false, reflections: int = 0) -> Swing:
	var beam := ArcBeam.new(4.0, 120.0, 10, is_finisher)
	var beams: Array[PlacedBeam] = [PlacedBeam.new(beam, Vector2.ZERO, Vector2.RIGHT)]
	for index in reflections:
		beams.append(PlacedBeam.new(beam, Vector2(3.0, index), Vector2.LEFT))
	return Swing.new(beams, kind)


func test_every_sword_has_its_own_voice() -> void:
	assert_eq(StrikeSounds.swing(&"spear", _swing(Swing.Kind.SLASH)), [&"swing_spear"])


func test_a_finisher_adds_a_surge_to_the_sword() -> void:
	assert_eq(
		StrikeSounds.swing(&"dawn", _swing(Swing.Kind.SLASH, true)), [&"swing_dawn", &"swing_finisher"])


func test_beams_off_the_walls_ring_once() -> void:
	assert_eq(
		StrikeSounds.swing(&"dawn", _swing(Swing.Kind.SLASH, false, 2)), [&"swing_dawn", &"mirror_flash"])


func test_an_echo_is_quieter_than_the_blow_it_repeats() -> void:
	assert_eq(StrikeSounds.swing_boost_db(_swing(Swing.Kind.SLASH)), 0.0)
	assert_lt(StrikeSounds.swing_boost_db(_swing(Swing.Kind.ECHO)), 0.0)


func test_a_finisher_lands_harder() -> void:
	var report := _report(0, 1)
	assert_eq(StrikeSounds.hit(report), &"hit_beam")
	report.is_finisher = true
	assert_eq(StrikeSounds.hit(report), &"hit_finisher")


func test_a_plain_wound_leaves_nothing_else_to_hear() -> void:
	assert_eq(StrikeSounds.aftermath(_report(2, 2)), [])


func test_what_happens_to_several_enemies_is_heard_once() -> void:
	var report := _report(0, 6)
	for index in 2:
		report.hits[index].blocked = true
		report.hits[2 + index].broke_shield = true
		report.hits[4 + index].slow_seconds = 1.0
	assert_eq(StrikeSounds.aftermath(report), [&"shield_block", &"shield_break", &"ice_chill"])


func test_the_dead_do_not_freeze() -> void:
	var report := _report(1)
	report.hits[0].slow_seconds = 1.0
	assert_eq(StrikeSounds.aftermath(report), [])


func test_items_are_heard_when_they_strike() -> void:
	var report := _report(0, 1)
	report.hits[0].source = StrikeReport.Source.TRAIL
	report.blasts = [StrikeReport.Blast.new(Vector2.ZERO), StrikeReport.Blast.new(Vector2.ONE)]
	report.chain_links = [Chain.Link.new()]
	assert_eq(StrikeSounds.aftermath(report), [&"light_trail", &"chain_spark", &"ember_seed_blast"])


func test_whoever_becomes_a_statue_is_heard_freezing() -> void:
	var report := _report(0, 1)
	report.hits[0].became_statue = true
	assert_eq(StrikeSounds.aftermath(report), [&"soldier_freeze"])


func test_shattered_ice_rings() -> void:
	var report := StrikeReport.new()
	report.hits.append(StrikeReport.Hit.new())
	assert_does_not_have(StrikeSounds.aftermath(report), StrikeSounds.SHATTER)
	report.hits[0].shattered = true
	assert_has(StrikeSounds.aftermath(report), StrikeSounds.SHATTER)


func test_a_critical_blow_lands_like_a_finisher_and_rings_like_glass() -> void:
	var report := _report(0, 1)
	report.is_critical = true
	report.blasts = [StrikeReport.Blast.critical(Vector2.ZERO, 1.6, 1)]
	assert_eq(StrikeSounds.hit(report), StrikeSounds.FINISHER_HIT)
	assert_eq(StrikeSounds.aftermath(report), [StrikeSounds.CRITICAL], "its blast is no ember seed")


func test_images_that_become_real_are_heard() -> void:
	var report := StrikeReport.new()
	assert_does_not_have(StrikeSounds.aftermath(report), StrikeSounds.IMAGES_AWAKE)
	report.awakened = [7]
	assert_has(StrikeSounds.aftermath(report), StrikeSounds.IMAGES_AWAKE)


func test_an_image_breaks_like_glass_and_not_like_a_body() -> void:
	var report := StrikeReport.new()
	var hit := StrikeReport.Hit.new()
	hit.was_image = true
	report.hits.append(hit)
	assert_has(StrikeSounds.aftermath(report), StrikeSounds.REFLECTION)
	assert_eq(StrikeSounds.deaths(report), [] as Array[StringName])


func test_a_thrown_crescent_rings_and_a_blow_out_of_a_dash_weighs() -> void:
	var beams: Array[PlacedBeam] = [PlacedBeam.new(ArcBeam.new(4.0, 120.0, 10), Vector2.ZERO, Vector2.RIGHT)]
	assert_eq(StrikeSounds.throw(&"dawn"), [&"swing_dawn", StrikeSounds.REFLECTION] as Array[StringName])
	assert_has(StrikeSounds.swing(&"dawn", Swing.new(beams, Swing.Kind.DASH)), StrikeSounds.FINISHER_SWING)


func test_the_elements_of_boons_are_heard() -> void:
	var report := _report(0, 1)
	assert_eq(StrikeSounds.aftermath(report), [])
	report.sparks.append(Chain.Link.new())
	report.slowed.append(1)
	report.froze.append(2)
	assert_eq(StrikeSounds.aftermath(report), [&"touch_ice", &"soldier_freeze", &"touch_spark"])


func test_whoever_catches_fire_is_heard() -> void:
	var report := _report(0, 1)
	report.caught_fire = [1]
	assert_eq(StrikeSounds.aftermath(report), [&"touch_fire"])


func test_a_boon_that_chills_is_not_heard_twice() -> void:
	var report := _report(0, 1)
	report.hits[0].slow_seconds = 1.0
	report.slowed.append(1)
	assert_eq(StrikeSounds.aftermath(report), [&"touch_ice"])


func test_the_last_shot_of_the_pistol_is_a_heavy_one_of_its_own() -> void:
	assert_eq(StrikeSounds.swing(&"antique_pistol", _swing(Swing.Kind.SLASH)), [&"swing_antique_pistol"])
	assert_eq(StrikeSounds.swing(&"antique_pistol", _swing(Swing.Kind.SLASH, true)), [&"pistol_heavy"])


func test_the_pistol_scatters_its_shots_with_one_sound() -> void:
	assert_eq(StrikeSounds.throw(&"antique_pistol"), [&"pistol_fan"] as Array[StringName])
