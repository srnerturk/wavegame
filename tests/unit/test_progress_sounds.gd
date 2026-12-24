extends GutTest
## The player hears how the run goes, each change once.

const State := RunSession.State
const FULL := 5

var sounds: ProgressSounds


func before_each() -> void:
	sounds = ProgressSounds.new()


func _notice(
	tier: int = 0, is_special_ready: bool = false, hearts: int = FULL, state: State = State.FIGHTING
) -> Array[StringName]:
	return sounds.notice(tier, is_special_ready, hearts, state)


func test_a_quiet_start() -> void:
	assert_eq(_notice(), [])


func test_only_a_rising_combo_is_heard() -> void:
	assert_eq(_notice(1), [&"combo_tier_up"])
	assert_eq(_notice(1), [])
	assert_eq(_notice(0), [])
	assert_eq(_notice(1), [&"combo_tier_up"])


func test_the_special_calls_once_for_every_filling() -> void:
	assert_eq(_notice(0, true), [&"special_ready"])
	assert_eq(_notice(0, true), [])
	assert_eq(_notice(0, false), [])
	assert_eq(_notice(0, true), [&"special_ready"])


func test_the_last_heart_beats_once() -> void:
	assert_eq(_notice(0, false, 2), [])
	assert_eq(_notice(0, false, 1), [&"low_heart"])
	assert_eq(_notice(0, false, 1), [])
	assert_eq(_notice(0, false, 0), [])


func test_the_door_is_heard_when_the_room_is_won() -> void:
	assert_eq(_notice(0, false, FULL, State.DOOR_OPEN), [&"door_open"])
	assert_eq(_notice(0, false, FULL, State.DOOR_OPEN), [])
	assert_eq(_notice(0, false, FULL, State.FIGHTING), [])


func test_only_a_run_that_ends_alive_is_celebrated() -> void:
	assert_eq(_notice(0, false, 3, State.ENDED), [&"run_won"])
	sounds = ProgressSounds.new()
	assert_eq(_notice(0, false, 0, State.ENDED), [])
