extends StoryTest
## The story of the Broken Palace inside a real run: the throne that wakes, what is said, and the last morning.


func test_the_throne_wakes_and_makes_way_for_the_king() -> void:
	_meet_boss(ChapterCatalog.BROKEN_PALACE)
	assert_true(store.progress.has_seen(Story.KING_RISES))
	var scene: KingRising = story.find_children("*", "KingRising", false, false)[0]
	var throne: Node3D = scene.get_node("Throne")
	var asleep := throne.position.y
	assert_lt(asleep, 0.0, "its paws are not to be seen yet")
	await wait_seconds(KingRising.SECONDS_UNTIL_RISE - 0.4)
	_assert_heard([KingRising.GATE, KingRising.CANDLES, KingRising.DRAWING, KingRising.WAKING])
	assert_null(run._boss, "the rules wait")
	assert_gt(throne.position.y, asleep)
	await wait_seconds(1.6)
	assert_true(run._boss is CrownedKing)
	assert_false(throne.is_visible_in_tree(), "there is only one of him")
	await wait_seconds(BossEntrance.ROAR_SECONDS)
	assert_eq(_talk()._bubble._line.speaker, EnemyCatalog.CROWNED_KING)
	await _read_on()
	assert_false(story.is_telling)
	_assert_fight_goes_on()


func test_the_entrance_of_the_king_is_short() -> void:
	assert_lte(KingRising.SECONDS_UNTIL_RISE + BossEntrance.ROAR_SECONDS, 8.0)


func test_skipping_the_throne_leads_into_the_fight() -> void:
	_meet_boss(ChapterCatalog.BROKEN_PALACE)
	await _skip()
	assert_false(story.is_telling)
	await wait_seconds(BossEntrance.LEAVE_SECONDS + 1.0)
	assert_true((run._boss as CrownedKing).is_riding)
	assert_eq(story.get_child_count(), 0)
	_assert_fight_goes_on()


## Both of them are known already, and he calls out as he comes.
func _fight_king() -> CrownedKing:
	store.progress.remember_seen(Story.KING_RISES)
	_meet_boss(ChapterCatalog.BROKEN_PALACE)
	run._player.is_protected = true
	await wait_until(func() -> bool: return run._boss != null, 2.0)
	return run._boss as CrownedKing


func _said() -> String:
	return _talk()._bubble._line.text


func test_the_king_and_the_knight_talk_without_stopping_the_fight() -> void:
	var king := await _fight_king()
	assert_string_starts_with(_said(), "TALK_CROWNED_KING_AGAIN")
	king.enter_stage(2)
	await wait_process_frames(2)
	assert_eq(_said(), "TALK_CROWNED_KING_STANDS_1", "nobody talks into it")
	assert_eq(story.get_child_count(), 1)
	assert_false(story.is_telling)
	assert_true(run._player.is_physics_processing())
	await wait_seconds(Conversation.seconds_for(tr("TALK_CROWNED_KING_STANDS_1")) + 0.2)
	assert_eq(_said(), "TALK_CROWNED_KING_STANDS_2")
	king.light_flowed_back.emit()
	await wait_process_frames(2)
	assert_eq(_said(), "TALK_CROWNED_KING_SEES_1")


func test_he_sees_the_light_only_once() -> void:
	var king := await _fight_king()
	king.light_flowed_back.emit()
	story._hush()
	king.light_flowed_back.emit()
	await wait_process_frames(2)
	assert_null(_talk())


func test_whoever_has_fallen_says_nothing_more() -> void:
	var king := await _fight_king()
	king.light_flowed_back.emit()
	run._enemies.erase(run._enemies.find_key(king))
	king.queue_free()
	await wait_process_frames(3)
	assert_null(_talk())


func _sky() -> Environment:
	return (run.get_node("WorldEnvironment") as WorldEnvironment).environment


func _win_the_story() -> void:
	Run._chapter = ChapterCatalog.BROKEN_PALACE
	_start(Run.SWORDS[0])
	run._on_boss_gone(Vector3(2.0, 0.0, 2.0))


func test_the_knight_gives_its_light_and_morning_comes() -> void:
	var night := Run.LOOKS[ChapterCatalog.BROKEN_PALACE].environment
	var dark := night.background_color
	_win_the_story()
	assert_true(store.progress.has_seen(Story.KING_FALLS))
	var scene: GivenLight = story.find_children("*", "GivenLight", false, false)[0]
	await wait_seconds(GivenLight.CROWN_SECONDS + 0.2)
	assert_eq(_talk()._bubble._line.speaker, EnemyCatalog.CROWNED_KING)
	await _read_on()
	assert_eq(_sky().background_color, dark)
	await wait_seconds(GivenLight.TURN_SECONDS + GivenLight.GATHER_SECONDS + GivenLight.GIVE_SECONDS + 0.2)
	var pieces := scene.find_children("Piece*", "MeshInstance3D", true, false)
	_assert_heard([&"helmet_cracks"])
	assert_eq(pieces.filter(func(piece: MeshInstance3D) -> bool: return piece.visible).size(), Story.SUN_PIECES)
	await wait_seconds(GivenLight.RISE_SECONDS + GivenLight.MORNING_SECONDS)
	assert_true((scene.get_node("%Sun") as Node3D).visible)
	assert_gt(_sky().background_color.get_luminance(), dark.get_luminance() + 0.3)
	assert_eq(night.background_color, dark, "the next run begins at night")
	await wait_seconds(GivenLight.REST_SECONDS + 0.4)
	assert_eq(story.find_children("*", "PictureScene", true, false).size(), 1)
	assert_same(run._camera.target, run._player)


## It begins with the silence after the last word and must not begin again with the pictures.
func test_one_music_leads_from_the_last_word_to_the_last_picture() -> void:
	_win_the_story()
	await wait_seconds(GivenLight.CROWN_SECONDS + 0.2)
	assert_null(story._score)
	await _read_on()
	var score: AudioStreamPlayer = story._score
	assert_true(score.playing)
	(story.find_children("*", "GivenLight", false, false)[0] as GivenLight).over.emit()
	await wait_seconds(0.3)
	assert_true(score.playing)
	var pictures: PictureScene = story.find_children("*", "PictureScene", true, false)[0]
	assert_false((pictures.get_node("Music") as AudioStreamPlayer).playing)
	await _skip()
	await wait_seconds(StoryStage.SCORE_FADE_SECONDS + 0.2)
	assert_false(is_instance_valid(score))


func test_the_last_scene_is_short() -> void:
	assert_lte(GivenLight.CROWN_SECONDS + GivenLight.FLIGHT_SECONDS, 15.0)


func test_a_key_leads_from_one_step_of_it_to_the_next() -> void:
	_win_the_story()
	await wait_seconds(SkipPrompt.GRACE_SECONDS + 0.1)
	await _press_key()
	assert_not_null(_talk())
	await _read_on()
	await wait_seconds(SkipPrompt.GRACE_SECONDS + 0.1)
	for step in GivenLight.STEPS:
		assert_eq(story.find_children("*", "PictureScene", true, false).size(), 0)
		await _press_key()
	assert_eq(story.find_children("*", "PictureScene", true, false).size(), 1)


func test_the_candle_maker_speaks_over_the_last_picture() -> void:
	_win_the_story()
	(story.find_children("*", "GivenLight", false, false)[0] as GivenLight).over.emit()
	await wait_seconds(SkipPrompt.GRACE_SECONDS + 0.1)
	await _press_key()
	assert_null(_talk())
	await _press_key()
	assert_eq(_said(), "TALK_SUNRISE_1")
	assert_eq(story.find_children("*", "PictureScene", true, false).size(), 1, "the picture stays")
	await _read_on()
	assert_false(story.is_telling)
	assert_true((run.get_node("RunEndScreen") as CanvasLayer).visible)
	await wait_seconds(PictureScene.LEAVE_SECONDS + 0.2)
	assert_eq(story.get_child_count(), 0)


func test_the_last_scene_can_be_skipped_at_any_moment(
	seconds: float = use_parameters([1.0, 4.0, 9.0])
) -> void:
	_win_the_story()
	if seconds > 2.0:
		await wait_seconds(GivenLight.CROWN_SECONDS + 0.1)
		await _read_on()
		await wait_seconds(seconds - 2.0)
	await _skip()
	assert_false(story.is_telling)
	assert_true((run.get_node("RunEndScreen") as CanvasLayer).visible)
	await wait_seconds(GivenLight.LEAVE_SECONDS + 0.3)
	assert_eq(story.get_child_count(), 0)
	assert_false(run._player.is_overflowing)
	var morning := GivenLight.MORNING.environment
	assert_almost_eq(_sky().background_color.r, morning.background_color.r, 0.01, "it is morning all the same")


func test_the_second_victory_over_the_king_shows_the_result_at_once() -> void:
	store.progress.remember_seen(Story.KING_FALLS)
	_win_the_story()
	assert_true((run.get_node("RunEndScreen") as CanvasLayer).visible)
