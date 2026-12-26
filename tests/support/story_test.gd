class_name StoryTest
extends GutTest
## A real run in which the scenes of the story are told.

var store: FakeProgressStore
var run: Run
var story: StoryStage
var board: Soundboard


func before_each() -> void:
	store = FakeProgressStore.new()


func after_each() -> void:
	Run._sword = null
	Run._is_changing_sword = false
	Run._chapter = ChapterCatalog.FADING_CATHEDRAL
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func _start(sword: SwordResource = null) -> void:
	Run._sword = sword
	run = load("res://game/run/run.tscn").instantiate()
	run.progress_store = store
	add_child_autofree(run)
	story = run.get_node("StoryStage")
	board = run.get_node("Sounds/Board")
	watch_signals(board)


func _meet_boss(chapter := ChapterCatalog.FADING_CATHEDRAL) -> void:
	Run._chapter = chapter
	_start(Run.SWORDS[0])
	run._session.skip_to_boss()
	run._show_next_step()


func _press_key(key := KEY_SPACE) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	await wait_process_frames(2)


func _skip() -> void:
	await wait_seconds(SkipPrompt.GRACE_SECONDS + 0.1)
	await _press_key(KEY_ESCAPE)


func _talk() -> Conversation:
	var talks := story.find_children("*", "Conversation", true, false).filter(
		func(talk: Node) -> bool: return not talk.is_queued_for_deletion())
	return talks[0] if talks else null


## Reads to the end of whatever is being said.
func _read_on() -> void:
	await wait_seconds(SkipPrompt.GRACE_SECONDS + 0.1)
	while _talk():
		await _press_key()


func _assert_heard(expected: Array[StringName]) -> void:
	var heard := range(get_signal_emit_count(board, "played")).map(
		func(index: int) -> StringName: return get_signal_parameters(board, "played", index)[0])
	for sound in expected:
		assert_has(heard, sound)


func _is_choosing_sword() -> bool:
	return (run.get_node("SwordSelectScreen") as CanvasLayer).visible


func _assert_fight_goes_on() -> void:
	assert_true(run._player.is_physics_processing())
	assert_true(run.is_physics_processing())
	assert_true((run.get_node("RunHud") as CanvasLayer).visible)
	assert_same(run._camera.target, run._player)
	for candle in run._room.candles():
		assert_gt(candle.light_energy, 2.0)
