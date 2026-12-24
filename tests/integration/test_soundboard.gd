extends GutTest
## Sounds start, vary and stop when they should.

const LONG_SECONDS := 5.0

var board: Soundboard


func before_each() -> void:
	board = Soundboard.new()
	board.library = SoundLibrary.new()
	board.library.entries = [_entry(&"hit", 3), _entry(&"warning", 40)]
	board.library.entries[1].priority = VoiceLimiter.Priority.DANGER
	add_child_autofree(board)
	watch_signals(board)


func _entry(id: StringName, recordings: int) -> SoundEntry:
	var entry := SoundEntry.new()
	entry.id = id
	entry.max_voices = 40
	for index in recordings:
		entry.recordings.append(_silence(LONG_SECONDS))
	return entry


func _silence(seconds: float) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 8000
	var data := PackedByteArray()
	data.resize(int(seconds * 8000) * 2)
	stream.data = data
	return stream


func test_tells_what_it_plays() -> void:
	board.play(&"hit")
	assert_signal_emitted_with_parameters(board, "played", [&"hit"])


func test_a_refused_sound_is_not_played() -> void:
	board.library.entries[0].max_voices = 1
	board.play(&"hit")
	board.play(&"hit")
	assert_signal_emit_count(board, "played", 1)
	assert_eq(board.get_child_count(), 1)


func test_a_finished_sound_makes_room() -> void:
	board.library.entries[0].max_voices = 1
	board.library.entries[0].recordings = [_silence(0.05)]
	board.play(&"hit")
	assert_true(await wait_until(func() -> bool: return board.get_child_count() == 0, 2.0))
	board.play(&"hit")
	assert_signal_emit_count(board, "played", 2)


func test_never_plays_the_same_recording_twice_in_a_row() -> void:
	for turn in 30:
		board.play(&"hit")
	var streams := board.get_children().map(
		func(voice: AudioStreamPlayer) -> AudioStream: return voice.stream)
	for turn in range(1, streams.size()):
		assert_ne(streams[turn], streams[turn - 1])


func test_a_sound_from_a_place_is_heard_from_there() -> void:
	var source := Node3D.new()
	source.position = Vector3(3.0, 0.0, -2.0)
	add_child_autofree(source)
	board.play_from(&"warning", source)
	var voice: AudioStreamPlayer3D = board.get_child(0)
	assert_eq(voice.global_position, source.global_position)


func test_a_sound_can_come_from_an_empty_place() -> void:
	board.play_at(&"hit", Vector3(4.0, 0.0, 1.0))
	assert_eq((board.get_child(0) as AudioStreamPlayer3D).global_position, Vector3(4.0, 0.0, 1.0))


func test_one_source_may_be_heard_again_and_again() -> void:
	var source := Node3D.new()
	add_child(source)
	for turn in 3:
		board.play_from(&"warning", source)
	source.queue_free()
	assert_true(await wait_until(func() -> bool: return board.get_child_count() == 0, 1.0))


func test_a_source_can_be_hushed_while_the_others_go_on() -> void:
	var sources: Array[Node3D] = [Node3D.new(), Node3D.new()]
	for source in sources:
		add_child_autofree(source)
		board.play_from(&"warning", source)
	board.hush(sources[0])
	assert_true(await wait_until(func() -> bool: return board.get_child_count() == 1, 1.0))
	await wait_seconds(0.1)
	assert_eq(board.get_child_count(), 1)


func test_danger_makes_room_for_itself() -> void:
	for turn in VoiceLimiter.BUDGET:
		board.play(&"hit")
	board.play(&"warning")
	assert_signal_emitted_with_parameters(board, "played", [&"warning"])
	assert_true(await wait_until(
		func() -> bool: return board.get_child_count() == VoiceLimiter.BUDGET, 1.0))


func test_a_warning_dies_with_the_one_who_gave_it() -> void:
	var source := Node3D.new()
	add_child(source)
	board.play_from(&"warning", source)
	source.queue_free()
	assert_true(await wait_until(func() -> bool: return board.get_child_count() == 0, 1.0))


func test_goes_quiet_in_real_time_even_when_the_game_stands_still() -> void:
	board.play(&"hit")
	Engine.time_scale = 0.05
	board.fade_out(0.1)
	var is_quiet: bool = await wait_until(func() -> bool: return board.get_child_count() == 0, 0.05)
	Engine.time_scale = 1.0
	assert_true(is_quiet)
