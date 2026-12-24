extends GutTest
## A crowd may ask for a sound far more often than an ear can bear.

const Priority := VoiceLimiter.Priority

var limiter: VoiceLimiter


func before_each() -> void:
	limiter = VoiceLimiter.new()


func _start(id: StringName, priority: Priority, moment: int = 0) -> VoiceLimiter.Voice:
	return limiter.try_start(id, priority, 40, 0, moment)


func _fill(id: StringName, priority: Priority) -> Array[VoiceLimiter.Voice]:
	var voices: Array[VoiceLimiter.Voice] = []
	for index in VoiceLimiter.BUDGET:
		voices.append(_start(id, priority, index))
		watch_signals(voices[index])
	return voices


func test_plays_no_more_voices_than_allowed() -> void:
	var started := range(40).filter(
		func(moment: int) -> bool: return limiter.try_start(&"hit", Priority.HIT, 3, 0, moment) != null)
	assert_eq(started.size(), 3)


func test_a_finished_voice_makes_room() -> void:
	var voice := limiter.try_start(&"hit", Priority.HIT, 1, 0, 0)
	assert_null(limiter.try_start(&"hit", Priority.HIT, 1, 0, 10))
	limiter.finish(voice)
	assert_not_null(limiter.try_start(&"hit", Priority.HIT, 1, 0, 20))


func test_leaves_a_gap_between_two_voices() -> void:
	limiter.try_start(&"hit", Priority.HIT, 3, 50, 100)
	assert_null(limiter.try_start(&"hit", Priority.HIT, 3, 50, 149))
	assert_not_null(limiter.try_start(&"hit", Priority.HIT, 3, 50, 150))


func test_a_refused_voice_does_not_stretch_the_gap() -> void:
	limiter.try_start(&"hit", Priority.HIT, 3, 50, 100)
	limiter.try_start(&"hit", Priority.HIT, 3, 50, 140)
	assert_not_null(limiter.try_start(&"hit", Priority.HIT, 3, 50, 150))


func test_sounds_do_not_take_each_others_room() -> void:
	limiter.try_start(&"hit", Priority.HIT, 1, 50, 0)
	assert_not_null(limiter.try_start(&"warning", Priority.DANGER, 1, 50, 0))


func test_danger_silences_the_oldest_of_the_least_important() -> void:
	var hits := _fill(&"hit", Priority.HIT)
	limiter.finish(hits[5])
	var death := _start(&"death", Priority.DEATH, 90)
	watch_signals(death)
	assert_not_null(_start(&"warning", Priority.DANGER, 100))
	assert_signal_emitted(death, "silenced")
	assert_signal_not_emitted(hits[0], "silenced")
	assert_not_null(_start(&"warning", Priority.DANGER, 101))
	assert_signal_emitted(hits[0], "silenced")
	assert_signal_not_emitted(hits[1], "silenced")


func test_a_full_budget_turns_away_what_matters_less() -> void:
	var hits := _fill(&"hit", Priority.HIT)
	assert_null(_start(&"death", Priority.DEATH, 100))
	assert_signal_not_emitted(hits[0], "silenced")


func test_danger_is_never_silenced_for_another_kind_of_sound() -> void:
	var warnings := _fill(&"warning", Priority.DANGER)
	assert_null(_start(&"fuse", Priority.DANGER, 100))
	assert_null(_start(&"hurt", Priority.PLAYER, 100))
	assert_signal_not_emitted(warnings[0], "silenced")
	assert_not_null(_start(&"warning", Priority.DANGER, 100))
	assert_signal_emitted(warnings[0], "silenced")
