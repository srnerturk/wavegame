extends GutTest

const STEP := 0.15
const RUNNER := EnemyCatalog.RUNNER
const ARCHER := EnemyCatalog.ARCHER

var alive: Dictionary[StringName, int]


func before_each() -> void:
	alive = {}


func _runners(count: int) -> Array:
	var wave := []
	for i in count:
		wave.append(RUNNER)
	return wave


## Runs the clock, lets the newcomers live and returns them.
func _run(director: WaveDirector, seconds: float) -> Array[StringName]:
	var spawned: Array[StringName] = []
	for i in roundi(seconds / STEP):
		for id in director.tick(STEP, alive):
			spawned.append(id)
			alive[id] = alive.get(id, 0) + 1
	return spawned


func _kill(director: WaveDirector, count: int, id: StringName = RUNNER) -> void:
	for i in count:
		director.enemy_died()
		alive[id] -= 1


func test_enemies_come_out_one_by_one() -> void:
	var director := WaveDirector.new([_runners(12)])
	assert_eq(director.tick(STEP, alive).size(), 1)
	assert_eq(director.tick(STEP / 2.0, alive).size(), 0)
	assert_eq(director.tick(STEP / 2.0, alive).size(), 1)


func test_next_wave_comes_when_most_of_the_last_one_is_dead() -> void:
	var director := WaveDirector.new([_runners(10), _runners(10)])
	assert_eq(_run(director, 3.0).size(), 10)
	_kill(director, 7)
	assert_eq(_run(director, 3.0).size(), 0)
	_kill(director, 1)
	assert_eq(_run(director, 3.0).size(), 10)


func test_next_wave_comes_after_twenty_seconds_anyway() -> void:
	var director := WaveDirector.new([_runners(10), _runners(10)])
	assert_eq(_run(director, 19.5).size(), 10)
	assert_eq(_run(director, 3.0).size(), 10)


func test_a_full_room_makes_enemies_wait() -> void:
	var director := WaveDirector.new([_runners(12)])
	alive[RUNNER] = 40
	assert_eq(_run(director, 3.0).size(), 0)
	alive[RUNNER] = 39
	assert_eq(_run(director, 3.0).size(), 1)


func test_a_kind_at_its_limit_waits_while_others_pass() -> void:
	var limit := EnemyCatalog.find(ARCHER).max_alive
	var wave := []
	for i in limit + 1:
		wave.append(ARCHER)
	var director := WaveDirector.new([wave + [RUNNER]])
	var spawned := _run(director, 3.0)
	assert_eq(spawned.count(ARCHER), limit)
	assert_eq(spawned.count(RUNNER), 1)
	_kill(director, 1, ARCHER)
	assert_eq(_run(director, 3.0), [ARCHER] as Array[StringName])


func test_is_cleared_only_after_every_wave_is_dead() -> void:
	var director := WaveDirector.new([_runners(2), _runners(2)])
	assert_false(director.is_cleared)
	_run(director, 1.5)
	_kill(director, 2)
	assert_false(director.is_cleared)
	_run(director, 1.5)
	_kill(director, 1)
	assert_false(director.is_cleared)
	_kill(director, 1)
	assert_true(director.is_cleared)


func test_the_cleared_share_counts_waves_that_are_still_to_come() -> void:
	var director := WaveDirector.new([_runners(2), _runners(6)])
	assert_eq(director.cleared_share, 0.0)
	_run(director, 1.0)
	director.enemy_died()
	director.enemy_died()
	assert_almost_eq(director.cleared_share, 0.25, 0.001)


func test_uninvited_guests_never_clear_more_than_everything() -> void:
	var director := WaveDirector.new([_runners(1)])
	for i in 3:
		director.enemy_died()
	assert_eq(director.cleared_share, 1.0)


func test_who_joins_a_wave_has_to_fall_too() -> void:
	var director := WaveDirector.new([_runners(2)])
	_run(director, 1.0)
	director.enemies_joined(1)
	_kill(director, 2)
	assert_false(director.is_cleared)
	assert_lt(director.cleared_share, 1.0)
	director.enemy_died()
	assert_true(director.is_cleared)
