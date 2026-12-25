extends GutTest
## The knight answers what happens in the run with its whole body. None of it changes the rules.

var run: Run
var body: CharacterModel


func before_each() -> void:
	Run._sword = Run.SWORDS[0]
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	body = run._player.get_node("Body")
	await wait_physics_frames(2)


func after_each() -> void:
	Run._sword = null
	Engine.time_scale = 1.0
	Input.action_release("dash")


func test_casts_with_its_free_hand(id: StringName = use_parameters([Spell.ICE_WAVE, Spell.FLAME_WAVE])) -> void:
	run._session.spells.learn(Spell.find(id))
	run._on_spell_requested()
	await wait_process_frames(2)
	assert_true(body.is_playing(id))


func test_gathers_before_a_special_breaks_loose() -> void:
	run._session._charge.add_rooms(9.0)
	run._on_special_requested()
	await wait_process_frames(2)
	assert_true(body.is_playing(&"dawn_gather"))
	assert_true(await wait_until(func() -> bool: return body.is_playing(&"dawn_9"), 2.0))
	assert_false(body.is_playing(&"dawn_gather"))


func test_slides_out_of_a_dash() -> void:
	Input.action_press("dash")
	assert_true(await wait_until(func() -> bool: return body.is_playing(&"dash"), 1.0))
	assert_true(await wait_until(func() -> bool: return body.is_playing(&"dash_end"), 1.0))
	assert_false(run._player._dash.is_active)


func test_a_blow_after_a_dash_does_not_wait_for_the_slide() -> void:
	Input.action_press("dash")
	await wait_until(func() -> bool: return body.is_playing(&"dash_end"), 1.0)
	run._on_slash_requested()
	await wait_process_frames(2)
	assert_true(body.is_playing(&"dawn_dash"))
	assert_false(body.is_playing(&"dash_end"))


func test_falls_on_its_knees_before_the_result_shows() -> void:
	run._lose()
	await wait_process_frames(2)
	assert_true(run._player.visible)
	assert_true(body.is_playing(&"defeat"))
	assert_false(run._end_screen.visible)
	assert_true(await wait_until(func() -> bool: return run._end_screen.visible, Run.DEFEAT_PAUSE_SECONDS + 1.0))
