extends GutTest
## What happens in the run is heard.

var run: Run
var sounds: RunSounds
var board: Soundboard


func before_each() -> void:
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	sounds = run.get_node("Sounds")
	board = sounds.get_node("Board")
	watch_signals(board)


func after_each() -> void:
	Run._sword = null


func _played() -> Array:
	return range(get_signal_emit_count(board, "played")).map(
		func(index: int) -> StringName: return get_signal_parameters(board, "played", index)[0])


func _report(kills: int, survivors: int = 0) -> StrikeReport:
	var report := StrikeReport.new()
	for index in kills + survivors:
		var hit := StrikeReport.Hit.new()
		hit.died = index < kills
		report.hits.append(hit)
	return report


func _enter_runner() -> Enemy:
	var enemy: Enemy = load("res://game/enemies/runner.tscn").instantiate()
	enemy.prey = run.get_node("Player")
	enemy.position = Vector3(0.9, 0.0, 0.0)
	run.add_child(enemy)
	return enemy


func _enter_bomber() -> Bomber:
	var bomber: Bomber = load("res://game/enemies/bomber.tscn").instantiate()
	bomber.prey = run.get_node("Player")
	bomber.position = Vector3(4.0, 0.0, 0.0)
	run.add_child(bomber)
	return bomber


func _enter_trap(path: String) -> Hazard:
	var trap: Hazard = load(path).instantiate()
	run.add_child(trap)
	return trap


func _swing(is_finisher: bool, kind := Swing.Kind.SLASH) -> Swing:
	var beam := ArcBeam.new(4.0, 120.0, 10, is_finisher)
	return Swing.new([PlacedBeam.new(beam, Vector2.ZERO, Vector2.RIGHT)], kind)


func test_every_sound_has_recordings_and_a_channel() -> void:
	for entry in board.library.entries:
		assert_gt(entry.recordings.size(), 0, entry.id)
		assert_ne(AudioServer.get_bus_index(entry.bus), -1, entry.id)
		assert_false(entry.recordings.has(null), entry.id)


func test_the_bell_is_heard_when_it_rings() -> void:
	var ringer: BellRinger = load("res://game/enemies/bell_ringer.tscn").instantiate()
	ringer.prey = run.get_node("Player")
	run.add_child(ringer)
	sounds.follow(ringer, EnemyCatalog.BELL_RINGER)
	ringer.bell_rung.emit()
	assert_true(RunSounds.BELL in _played())


func test_only_the_fire_bar_and_the_storm_go_round() -> void:
	for entry in board.library.entries:
		for recording in entry.recordings:
			assert_eq(
				recording is AudioStreamOggVorbis and (recording as AudioStreamOggVorbis).loop,
				entry.id in [RunSounds.FIRE_BAR, RunSounds.STORM], entry.id)
			if recording is AudioStreamWAV:
				assert_eq((recording as AudioStreamWAV).loop_mode, AudioStreamWAV.LOOP_DISABLED, entry.id)


func test_whatever_warns_of_danger_may_not_be_silenced() -> void:
	for entry in board.library.entries:
		if entry.bus == &"Danger" and entry.id != RunSounds.HURT:
			assert_eq(entry.priority, VoiceLimiter.Priority.DANGER, entry.id)


func test_the_channels_lead_where_the_settings_will_look(params: Array = use_parameters([
	["Danger", &"Effects"], ["Action", &"Effects"], ["Ambience", &"Effects"],
	["Effects", &"Master"], ["Music", &"Master"], ["Interface", &"Master"],
])) -> void:
	assert_eq(AudioServer.get_bus_send(AudioServer.get_bus_index(params[0])), params[1])


func test_every_sword_is_heard_with_its_special() -> void:
	for sword in Run.SWORDS:
		sounds.swing(sword.id, _swing(false))
		sounds.special_released(sword.id)
	assert_eq(_played(), [
		&"swing_dawn", &"special_sunrise", &"swing_spear", &"special_horizon",
		&"swing_hammer", &"special_sunfall",
		&"swing_daggers", &"special_thousand_cuts", &"swing_whip", &"special_comet_tail",
		&"swing_antique_pistol", &"special_meridian"])


func test_the_pistol_is_heard_being_loaded() -> void:
	sounds.reload_started()
	sounds.reloaded()
	assert_eq(_played(), [RunSounds.RELOAD, RunSounds.LOADED])


func test_what_the_light_gives_is_heard() -> void:
	var boons: BoonScreen = run.get_node("BoonScreen")
	boons.chosen.disconnect(run._on_boon_chosen)
	boons.chosen.emit(0)
	sounds.knight_returned()
	sounds.goal_reached()
	assert_eq(_played(), [RunSounds.BOON, RunSounds.RETURN, RunSounds.GOAL])


func test_the_library_holds_every_sound_of_the_pistol_and_the_boons() -> void:
	for id: StringName in [
		StrikeSounds.HEAVY_SHOT, StrikeSounds.FAN, StrikeSounds.TOUCH_FIRE, StrikeSounds.TOUCH_ICE,
		StrikeSounds.TOUCH_SPARK, RunSounds.LASTING_CANDLE]:
		assert_true(
			board.library.entries.any(func(entry: SoundEntry) -> bool: return entry.id == id), id)


func test_the_touch_of_a_boon_stays_below_every_danger() -> void:
	for id: StringName in [StrikeSounds.TOUCH_FIRE, StrikeSounds.TOUCH_ICE, StrikeSounds.TOUCH_SPARK]:
		var entry := board.library.find(id)
		assert_eq(entry.priority, VoiceLimiter.Priority.REST, id)
		assert_lt(entry.volume_db, -6.0, id)


func test_an_echo_is_heard_from_further_away() -> void:
	sounds.swing(&"dawn", _swing(false))
	sounds.swing(&"dawn", _swing(false, Swing.Kind.ECHO))
	assert_lt(
		(board.get_child(1) as AudioStreamPlayer).volume_db,
		(board.get_child(0) as AudioStreamPlayer).volume_db)


func test_a_landed_slash_is_heard() -> void:
	sounds.slash_landed(_report(0, 2), 0)
	assert_eq(_played(), [&"hit_beam"])


func test_deaths_follow_one_another() -> void:
	# The frame that loads the scene is long enough to swallow the pauses between them.
	await wait_process_frames(3)
	sounds.strike_spread(_report(3))
	await wait_seconds(0.3)
	assert_eq(_played(), [&"enemy_death", &"enemy_death", &"enemy_death"])


func test_what_a_strike_does_besides_is_heard_with_it() -> void:
	var report := _report(0, 1)
	report.hits[0].blocked = true
	sounds.strike_spread(report)
	assert_eq(_played(), [&"shield_block"])


func test_a_blow_sounds_like_what_it_did() -> void:
	sounds.player_struck(Hearts.Outcome.BLOCKED)
	sounds.player_struck(Hearts.Outcome.HURT)
	assert_eq(_played(), [&"player_ward_block", &"player_hurt"])


func test_death_silences_everything_but_itself() -> void:
	var trap := _enter_trap("res://game/hazards/fire_bar.tscn")
	sounds.follow_hazards([trap])
	sounds.player_struck(Hearts.Outcome.HURT)
	sounds.player_struck(Hearts.Outcome.DIED)
	await wait_seconds(RunSounds.DEFEAT_FADE_SECONDS + 0.2)
	assert_eq(board.get_child_count(), 1)
	assert_eq(_played().back(), &"player_death")


func test_traps_behind_the_result_stay_silent() -> void:
	var spikes: Spikes = _enter_trap("res://game/hazards/spikes.tscn")
	sounds.follow_hazards([spikes])
	sounds.player_struck(Hearts.Outcome.DIED)
	spikes.phase_changed.emit(HazardCycle.Phase.WARNING)
	assert_eq(_played(), [&"player_death"])


func test_a_goblin_is_heard_coming_and_drawing_its_blade() -> void:
	var goblin := _enter_runner()
	sounds.follow(goblin, EnemyCatalog.RUNNER)
	await wait_for_signal(goblin.attack_started, 2.0)
	assert_eq(_played(), [&"enemy_emerge", &"runner_windup"])


func test_every_enemy_that_strikes_itself_warns_in_its_own_voice() -> void:
	for kind in [
		EnemyCatalog.RUNNER, EnemyCatalog.SWARMLING, EnemyCatalog.SHIELDBEARER,
		EnemyCatalog.ARCHER, EnemyCatalog.BOMBER
	]:
		assert_true(RunSounds.WINDUPS.has(kind), kind)
	assert_false(RunSounds.WINDUPS.has(EnemyCatalog.EMBER_MAGE), "its embers warn instead")


func test_a_barrel_blows_up_where_it_stood() -> void:
	var bomber := _enter_bomber()
	sounds.follow(bomber, EnemyCatalog.BOMBER)
	bomber.exploded.emit()
	assert_eq(_played(), [&"enemy_emerge", &"bomber_blast"])
	bomber.free()
	assert_eq((board.get_child(-1) as Node3D).position, Vector3(4.0, 0.0, 0.0))


func test_embers_warn_and_then_burn() -> void:
	var patch: FirePatch = load("res://game/enemies/fire_patch.tscn").instantiate()
	patch.prey = run.get_node("Player")
	run.add_child(patch)
	sounds.follow_threat(patch)
	patch.ignited.emit()
	assert_eq(_played(), [&"ember_warning", &"fire_burn"])


func test_an_arrow_is_heard_leaving_the_bow() -> void:
	var arrow: Arrow = load("res://game/enemies/arrow.tscn").instantiate()
	arrow.prey = run.get_node("Player")
	run.add_child(arrow)
	sounds.follow_threat(arrow)
	assert_eq(_played(), [&"arrow_release"])


func test_a_trap_is_heard_warning_and_striking(params: Array = use_parameters([
	["res://game/hazards/spikes.tscn", &"spikes_warning", &"spikes_rise"],
	["res://game/hazards/flame_jet.tscn", &"flame_warning", &"fire_burn"],
])) -> void:
	var trap: TimedHazard = _enter_trap(params[0])
	sounds.follow_hazards([trap])
	trap.phase_changed.emit(HazardCycle.Phase.WARNING)
	trap.phase_changed.emit(HazardCycle.Phase.OPEN)
	assert_eq(_played(), [params[1], params[2]])
	trap.phase_changed.emit(HazardCycle.Phase.CLOSED)
	await _assert_soon(board.get_child_count, 0)


## It lies there in pieces long after the danger is over.
func test_what_has_fallen_goes_on_shattering_when_it_has_become_harmless(params: Array = use_parameters([
	["res://game/hazards/falling_icicle.tscn", &"icicle_warning", &"icicle_fall"],
	["res://game/hazards/falling_shelf.tscn", &"shelf_warning", &"shelf_crash"],
])) -> void:
	var trap: TimedHazard = _enter_trap(params[0])
	sounds.follow_hazards([trap])
	for phase: HazardCycle.Phase in [
		HazardCycle.Phase.WARNING, HazardCycle.Phase.OPEN, HazardCycle.Phase.CLOSED]:
		trap.phase_changed.emit(phase)
	assert_eq(_played(), [params[1], params[2]])
	await _assert_soon(board.get_child_count, 1)


func test_a_trap_that_is_already_warning_is_heard_at_once() -> void:
	var spikes: Spikes = load("res://game/hazards/spikes.tscn").instantiate()
	spikes.head_start_seconds = spikes.closed_seconds + 0.01
	run.add_child(spikes)
	sounds.follow_hazards([spikes])
	assert_eq(_played(), [&"spikes_warning"])


func test_a_fire_bar_is_heard_until_the_room_is_won() -> void:
	var bar := _enter_trap("res://game/hazards/fire_bar.tscn")
	sounds.follow_hazards([bar])
	assert_eq(_played(), [&"fire_bar_loop"])
	await wait_seconds(0.1)
	assert_eq(board.get_child_count(), 1)
	bar.shut_down()
	await _assert_soon(board.get_child_count, 0)


func test_the_black_hole_is_heard_only_by_its_owner() -> void:
	sounds.special_started(false)
	assert_eq(_played(), [&"special_windup"])
	sounds.special_started(true)
	assert_has(_played(), &"black_hole_pull")


func test_music_steps_back_for_a_special() -> void:
	var amplifier: AudioEffectAmplify = AudioServer.get_bus_effect(
		AudioServer.get_bus_index(&"Music"), 0)
	sounds.special_started(false)
	await wait_seconds(0.2)
	assert_lt(amplifier.volume_db, -8.0)
	sounds.special_ended()
	await wait_seconds(0.5)
	assert_almost_eq(amplifier.volume_db, 0.0, 0.01)


func test_the_run_is_heard_as_it_goes() -> void:
	var session := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	sounds.watch(session)
	assert_eq(_played(), [])
	while session.state == RunSession.State.FIGHTING:
		for kind in session.tick(0.15):
			session.add_enemy(1, kind)
			session.hazard_struck([1])
			session.hazard_struck([1])
	sounds.watch(session)
	assert_has(_played(), &"door_open")


func test_the_music_follows_the_run() -> void:
	watch_signals(Music)
	var session := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	sounds.watch(session)
	assert_signal_emitted_with_parameters(Music, "mood_changed", [MusicPlayer.Mood.FIGHT])
	while session.hearts.current > 0:
		session.player_was_hit()
	sounds.watch(session)
	assert_signal_emitted_with_parameters(Music, "mood_changed", [MusicPlayer.Mood.CALM])


func test_choices_and_purchases_are_heard() -> void:
	var shop: ShopScreen = run.get_node("ShopScreen")
	shop.item_bought.emit()
	shop.heart_bought.emit()
	(run.get_node("SwordSelectScreen") as SwordSelectScreen).chosen.emit(Run.SWORDS[0])
	assert_eq(_played(), [&"shop_buy", &"heart_buy", &"ui_confirm"])


func test_moving_between_cards_is_heard_but_not_opening_a_screen() -> void:
	var cards: Array[Button] = [Button.new(), Button.new()]
	for card in cards:
		run.add_child(card)
	run.get_node("SwordSelectScreen").hide()
	cards[0].grab_focus()
	assert_eq(_played(), [])
	cards[1].grab_focus()
	assert_eq(_played(), [&"ui_move"])


func test_the_run_passes_its_room_and_strikes_on() -> void:
	(run.get_node("SwordSelectScreen") as SwordSelectScreen).chosen.emit(Run.SWORDS[1])
	(run.get_node("Player") as Player).slash_requested.emit()
	await wait_process_frames(2)
	assert_has(_played(), &"swing_spear")
	assert_true((Music.get_node("Fight") as AudioStreamPlayer).playing)


func test_the_dash_is_heard() -> void:
	(run.get_node("SwordSelectScreen") as SwordSelectScreen).chosen.emit(Run.SWORDS[0])
	(run.get_node("Player") as Player).dash_started.emit(Vector2.RIGHT)
	assert_has(_played(), &"dash")


func test_left_and_right_are_heard_as_they_are_seen() -> void:
	var listener: AudioListener3D = run.get_node("Player/Ears")
	var camera: Camera3D = run.get_node("IsoCamera")
	assert_true(listener.is_current())
	assert_almost_eq(listener.global_basis.x, camera.global_basis.x, Vector3.ONE * 0.001)


func test_the_golem_is_heard_whenever_it_roars() -> void:
	var golem: EmberGolem = load("res://game/enemies/boss/ember_golem.tscn").instantiate()
	golem.prey = run.get_node("Player")
	run.add_child(golem)
	sounds.follow(golem, EnemyCatalog.EMBER_GOLEM)
	assert_eq(_played().count(&"golem_roar"), 1, "it enters roaring")
	await wait_seconds(0.2)
	golem.enter_stage(2)
	assert_eq(_played().count(&"golem_roar"), 2)


func _enter_follower(path: String, kind: StringName) -> Enemy:
	var enemy: Enemy = load(path).instantiate()
	enemy.prey = run.get_node("Player")
	enemy.position = Vector3(2.0, 0.0, 0.0)
	run.add_child(enemy)
	sounds.follow(enemy, kind)
	return enemy


func test_a_wolf_growls_and_then_leaps() -> void:
	var wolf: SnowWolf = _enter_follower("res://game/enemies/snow_wolf.tscn", EnemyCatalog.SNOW_WOLF)
	await wait_for_signal(wolf.leapt, 3.0)
	assert_eq(_played().slice(0, 3), [&"enemy_emerge", &"wolf_growl", &"wolf_leap"])


func test_the_archer_of_the_ramparts_draws_a_bow_of_his_own() -> void:
	var archer := _enter_follower("res://game/enemies/rampart_archer.tscn", EnemyCatalog.RAMPART_ARCHER)
	archer.attack_started.emit()
	assert_has(_played(), &"rampart_aim")


func test_a_soldier_is_heard_breaking_out_of_the_ice() -> void:
	var soldier := _enter_follower("res://game/enemies/frozen_soldier.tscn", EnemyCatalog.FROZEN_SOLDIER)
	soldier.freeze(0.1)
	await wait_seconds(0.2)
	assert_has(_played(), &"soldier_rise")


func test_a_goblin_leaves_the_ice_in_silence() -> void:
	var goblin := _enter_runner()
	sounds.follow(goblin, EnemyCatalog.RUNNER)
	goblin.freeze(0.1)
	await wait_seconds(0.2)
	assert_does_not_have(_played(), &"soldier_rise")


func test_the_commander_is_heard_in_all_he_does() -> void:
	var commander: DawnlessCommander = _enter_follower(
		"res://game/enemies/boss/dawnless_commander.tscn", EnemyCatalog.DAWNLESS_COMMANDER)
	assert_has(_played(), &"commander_roar")
	commander.blow_fell.emit(DuelAttack.BLOW)
	commander.blow_fell.emit(LungeAttack.BLOW)
	commander.knelt.emit()
	commander.ice_broken.emit()
	for sound: StringName in [&"commander_cut", &"commander_lunge", &"commander_freeze", &"commander_rise"]:
		assert_has(_played(), sound)


func test_the_commander_draws_back_a_blade_of_his_own() -> void:
	var commander := _enter_follower(
		"res://game/enemies/boss/dawnless_commander.tscn", EnemyCatalog.DAWNLESS_COMMANDER)
	commander.attack_started.emit()
	assert_has(_played(), &"commander_windup")
	assert_does_not_have(_played(), &"shieldbearer_windup")


func _enter_golem() -> EmberGolem:
	return _enter_follower("res://game/enemies/boss/ember_golem.tscn", EnemyCatalog.EMBER_GOLEM)


func test_the_golem_is_heard_before_and_when_it_strikes(params: Array = use_parameters([
	[FistAttack.BLOW, &"golem_windup", &"golem_fist"],
	[FireLanesAttack.BLOW, &"golem_windup", &"golem_fist"],
	[ChargeAttack.BLOW, &"golem_charge", &"golem_run"],
])) -> void:
	var golem := _enter_golem()
	golem.blow_prepared.emit(params[0])
	assert_eq(_played().back(), params[1])
	golem.blow_fell.emit(params[0])
	assert_eq(_played().back(), params[2])


func _voices_of(source: Node3D) -> int:
	return board.get_children().filter(func(player: Node) -> bool:
		return player.get_meta(Soundboard.SOURCE, 0) == source.get_instance_id()).size()


## A slow computer may spend the whole wait in one frame, before the fading had its turn.
func _assert_soon(count: Callable, wanted: int, why := "") -> void:
	await wait_until(func() -> bool: return count.call() == wanted, 2.0)
	assert_eq(count.call(), wanted, why)


func test_the_wall_ends_the_run_with_a_crash() -> void:
	var golem := _enter_golem()
	golem.blow_fell.emit(ChargeAttack.BLOW)
	golem.wall_struck.emit(Vector3.ZERO)
	assert_eq(_played().back(), &"golem_crash")
	await _assert_soon(_voices_of.bind(golem), 1, "only the crash is left of the run")


func test_an_attack_that_is_broken_off_falls_silent() -> void:
	var golem := _enter_golem()
	golem.blow_fell.emit(ChargeAttack.BLOW)
	golem.attack_broken_off.emit()
	await _assert_soon(_voices_of.bind(golem), 0)


func test_the_arms_of_fire_are_heard_until_they_die_down() -> void:
	var golem := _enter_golem()
	var bar: GolemFireBar = golem.get_node("FireBar")
	golem.fire_bar_lit.emit(bar)
	assert_eq(_played().back(), &"flame_warning")
	bar.ignited.emit()
	assert_eq(_played().back(), &"fire_bar_loop")
	bar.died_down.emit()
	await _assert_soon(_voices_of.bind(bar), 0)


func test_his_crescents_are_heard_flying() -> void:
	var crescent: IceCrescent = CrescentAttack.CRESCENT.instantiate()
	crescent.prey = run.get_node("Player")
	run.add_child(crescent)
	sounds.follow_threat(crescent)
	assert_eq(_played(), [&"ice_crescent"])


func test_the_storm_howls_until_it_calms_down() -> void:
	var commander: DawnlessCommander = _enter_follower(
		"res://game/enemies/boss/dawnless_commander.tscn", EnemyCatalog.DAWNLESS_COMMANDER)
	var storm := Snowstorm.new()
	commander.add_child(storm)
	commander.storm_rose.emit(storm)
	assert_has(_played(), RunSounds.STORM)
	assert_eq(_voices_of(storm), 1)
	storm.calm()
	await _assert_soon(_voices_of.bind(storm), 0)


func test_the_music_of_the_ramparts_follows_a_run_there() -> void:
	var session := RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), [],
		ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS))
	sounds.watch(session)
	assert_true((Music.get_node("RampartsFight") as AudioStreamPlayer).playing)
	Music.play(MusicPlayer.Mood.CALM)


func test_a_boss_has_music_of_its_own_until_it_is_over(params: Array = use_parameters([
	[ChapterCatalog.FADING_CATHEDRAL, "Golem"], [ChapterCatalog.FROZEN_RAMPARTS, "Commander"],
	[ChapterCatalog.SUNKEN_LIBRARY, "Sage"], [ChapterCatalog.BROKEN_PALACE, "King"],
])) -> void:
	var session := RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), [], ChapterCatalog.find(params[0]))
	session.skip_to_boss()
	sounds.watch(session)
	assert_true((Music.get_node(params[1]) as AudioStreamPlayer).playing)
	watch_signals(Music)
	while session.hearts.current > 0:
		session.player_was_hit()
	sounds.watch(session)
	assert_signal_emitted_with_parameters(Music, "mood_changed", [MusicPlayer.Mood.CALM])


func test_the_golem_bursts_loudly() -> void:
	(run.get_node("BossStage") as BossStage).burst.emit(EnemyCatalog.EMBER_GOLEM)
	assert_has(_played(), &"golem_burst")


func test_the_enemies_of_the_library_warn_in_voices_of_their_own(params: Array = use_parameters([
	[EnemyCatalog.PAGE_CREATURE, &"page_windup"], [EnemyCatalog.SCRIBE, &"scribe_windup"],
	[EnemyCatalog.BLIND_LIBRARIAN, &"librarian_windup"], [EnemyCatalog.MIMIC, &"mimic_windup"],
	[EnemyCatalog.SAGE_IMAGE, &"sage_windup"], [EnemyCatalog.SHADOW_SAGE, &"sage_windup"],
])) -> void:
	var enemy := _enter_kind(params[0])
	enemy.attack_started.emit()
	assert_has(_played(), params[1])


func _enter_kind(kind: StringName) -> Enemy:
	return _enter_follower(EnemySpawner.SCENES[EnemyCatalog.find(kind).body].resource_path, kind)


func test_a_scribe_is_heard_writing_and_striking() -> void:
	var scribe: Scribe = _enter_kind(EnemyCatalog.SCRIBE)
	var beam := ArcBeam.new(4.0, 120.0, 10)
	scribe.learn([])
	assert_does_not_have(_played(), RunSounds.WRITING, "nothing to write down")
	scribe.learn([beam])
	assert_has(_played(), RunSounds.WRITING)
	scribe.blow_struck.emit(PlacedBeam.new(beam, Vector2.ZERO, Vector2.RIGHT))
	assert_has(_played(), RunSounds.COPIED_BLOW)


func test_the_librarian_is_heard_pricking_its_ears_and_striking() -> void:
	var librarian: BlindLibrarian = _enter_kind(EnemyCatalog.BLIND_LIBRARIAN)
	librarian.hear(Vector2(5.0, 0.0))
	librarian.hear(Vector2(5.0, 1.0))
	assert_eq(_played().count(RunSounds.PRICKED_EARS), 1, "it is on its way already")
	librarian.ground_struck.emit(Vector2.ZERO, BlindLibrarian.RADIUS)
	assert_has(_played(), RunSounds.BOOK_HAMMER)


func test_a_mimic_is_heard_waking_only_once() -> void:
	var mimic: Mimic = _enter_kind(EnemyCatalog.MIMIC)
	mimic.knock_back(Vector2.RIGHT)
	mimic.knock_back(Vector2.RIGHT)
	assert_eq(_played().count(RunSounds.MIMIC_WAKES), 1)


func test_whoever_splits_is_heard(kind: StringName = use_parameters(
	[EnemyCatalog.MIRAGE, EnemyCatalog.SHADOW_SAGE])) -> void:
	_enter_kind(kind).emit_signal(&"split", [] as Array[Vector3])
	assert_has(_played(), RunSounds.SPLIT)


func test_the_sage_is_heard_drinking_the_light_and_losing_it() -> void:
	var sage: ShadowSage = _enter_kind(EnemyCatalog.SHADOW_SAGE)
	assert_has(_played(), &"sage_roar")
	sage.light_drawn.emit()
	assert_has(_played(), &"light_swallowed")
	sage.light_burst.emit()
	assert_has(_played(), &"light_bursts")
	(run.get_node("BossStage") as BossStage).burst.emit(EnemyCatalog.SHADOW_SAGE)
	assert_has(_played(), &"sage_fall")


func test_the_king_is_heard_from_his_throne_to_his_fall() -> void:
	var king: CrownedKing = _enter_kind(EnemyCatalog.CROWNED_KING)
	assert_has(_played(), &"king_roar")
	king.throne_fell.emit()
	assert_has(_played(), &"throne_falls")
	king.shield_broken.emit()
	assert_has(_played(), &"light_bursts")
	var stage: BossStage = run.get_node("BossStage")
	stage.burst.emit(EnemyCatalog.CROWNED_KING)
	assert_has(_played(), &"king_fall")
	assert_does_not_have(_played(), &"crown_rolls")
	stage.crown_fell.emit()
	assert_has(_played(), &"crown_rolls")


func test_the_king_is_heard_before_and_when_he_strikes(params: Array = use_parameters([
	[ThroneCharge.BLOW, &"throne_windup", &"golem_run"], [&"throne_claw", &"throne_windup", &"golem_fist"],
	[&"king_cut", &"king_windup", &"king_cut"], [SlamAttack.BLOW, &"king_windup", &"golem_fist"],
])) -> void:
	var king: CrownedKing = _enter_kind(EnemyCatalog.CROWNED_KING)
	king.blow_prepared.emit(params[0])
	assert_eq(_played().back(), params[1])
	king.blow_fell.emit(params[0])
	assert_eq(_played().back(), params[2])


func test_the_gravedigger_borrows_his_voice(params: Array = use_parameters([
	[&"shovel_slam", &"golem_windup", &"golem_fist"], [&"shovel_sweep", &"king_windup", &"king_cut"],
])) -> void:
	var digger: Gravedigger = _enter_kind(EnemyCatalog.GRAVEDIGGER)
	assert_has(_played(), &"golem_roar")
	digger.blow_prepared.emit(params[0])
	assert_eq(_played().back(), params[1])
	digger.blow_fell.emit(params[0])
	assert_eq(_played().back(), params[2])


func test_only_the_throne_creaks_when_the_king_is_open() -> void:
	var king: CrownedKing = _enter_kind(EnemyCatalog.CROWNED_KING)
	king.left_open.emit(1.0)
	assert_has(_played(), &"throne_teeter")
	var creaks := _played().count(&"throne_teeter")
	king.enter_stage(2)
	await wait_seconds(0.15)
	king.left_open.emit(1.0)
	assert_eq(_played().count(&"throne_teeter"), creaks)


## His attack breaks off at that moment, and with it everything one hears from him.
func test_the_light_that_comes_home_outlasts_the_kings_attack() -> void:
	var king: CrownedKing = _enter_kind(EnemyCatalog.CROWNED_KING)
	king.blow_prepared.emit(DrainAttack.DRAIN)
	assert_eq(_played().back(), &"light_swallowed")
	king.light_flowed_back.emit()
	assert_eq(_played().back(), &"sun_returns")
	king.attack_broken_off.emit()
	await _assert_soon(_voices_of.bind(king), 0)
	assert_true(board.get_children().any(func(voice: Node) -> bool:
		return voice.stream.resource_path.get_file().begins_with("sun_returns")))


func test_a_piece_of_the_terrace_cracks_before_it_breaks_off() -> void:
	var ledge := LooseLedge.new()
	run.add_child(ledge)
	sounds.ledge_loosened(ledge)
	assert_eq(_played(), [&"terrace_cracks"])
	ledge.broke_away.emit()
	assert_eq(_played(), [&"terrace_cracks", &"golem_crash"])


func test_the_enemies_of_the_palace_warn_in_voices_of_their_own(params: Array = use_parameters([
	[EnemyCatalog.HOLLOW_ARMOUR, &"hollow_windup"], [EnemyCatalog.STONE_WHELP, &"whelp_windup"],
	[EnemyCatalog.RAM_BEARER, &"golem_charge"], [EnemyCatalog.CHAIN_WARDEN, &"anchor_swing"],
])) -> void:
	_enter_kind(params[0]).attack_started.emit()
	assert_has(_played(), params[1])


func test_a_whelp_is_heard_leaping_and_getting_stuck() -> void:
	var whelp: StoneWhelp = _enter_kind(EnemyCatalog.STONE_WHELP)
	whelp.leapt.emit()
	assert_has(_played(), &"wolf_leap")
	whelp.head_stuck.emit()
	assert_has(_played(), &"whelp_stuck")


func test_the_anchor_is_heard_all_the_way() -> void:
	var warden: ChainWarden = _enter_kind(EnemyCatalog.CHAIN_WARDEN)
	warden.anchor_thrown.emit()
	assert_eq(_played().back(), &"anchor_chain")
	warden.anchor_stuck.emit()
	assert_eq(_played().back(), &"anchor_hit")
	# The frame that loads the scene is long enough to swallow the pause.
	await wait_process_frames(3)
	await wait_seconds(0.1)
	warden.prey_caught.emit()
	assert_eq(_played().back(), &"anchor_chain")
	warden.fists_raised.emit()
	assert_eq(_played().back(), &"shieldbearer_windup")


func test_the_ram_is_heard_for_as_long_as_it_runs() -> void:
	var ram: RamBearer = _enter_kind(EnemyCatalog.RAM_BEARER)
	ram.run_started.emit()
	assert_eq(_played().back(), &"golem_run")
	ram.run_ended.emit()
	await _assert_soon(_voices_of.bind(ram), 0)


func test_the_banners_tighten_before_the_wind_howls() -> void:
	var wind: Wind = load("res://game/hazards/wind.tscn").instantiate()
	run.add_child(wind)
	sounds.follow_hazards([wind])
	wind.phase_changed.emit(HazardCycle.Phase.WARNING)
	assert_eq(_played(), [&"banners_tighten"])
	wind.phase_changed.emit(HazardCycle.Phase.OPEN)
	assert_eq(_played(), [&"banners_tighten", RunSounds.STORM])


func test_the_ball_is_heard_until_the_room_is_won() -> void:
	var ball: SwingingBall = _enter_trap("res://game/hazards/swinging_ball.tscn")
	sounds.follow_hazards([ball])
	ball.swooped.emit()
	assert_eq(_played(), [&"iron_ball_swing"])
	ball.enemies_struck.emit([1] as Array[int])
	assert_eq(_played(), [&"iron_ball_swing", &"shield_block"])
	ball.shut_down()
	await _assert_soon(_voices_of.bind(ball), 0)


func test_nobody_falls_or_clings_in_silence() -> void:
	var report := StrikeReport.new()
	report.clung = [7]
	sounds.strike_spread(report)
	assert_eq(_played(), [&"edge_cling"])


func test_ink_does_not_sound_like_fire() -> void:
	var drop := InkDrop.create(Vector3.ZERO, run.get_node("Player"))
	run.add_child(drop)
	sounds.follow_threat(drop)
	drop.ignited.emit()
	assert_eq(_played(), [&"sage_windup", &"ink_splash"])
