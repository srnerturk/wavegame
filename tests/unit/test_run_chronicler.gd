extends GutTest
## What happened in a run is written down, so that balance rests on real games.

var diary: FakeRunDiary
var run: RunSession
var chronicler: RunChronicler


func before_each() -> void:
	diary = FakeRunDiary.new()
	run = RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	chronicler = RunChronicler.new(run, &"dawn", diary)


func _tick(seconds: float) -> void:
	chronicler.tick(seconds)


func _win_room() -> void:
	var id := 1
	while run.state == RunSession.State.FIGHTING:
		for kind in run.tick(0.15):
			run.add_enemy(id, kind)
			run.enemy_expired(id)
			id += 1


func _die_of(source: StringName) -> void:
	while run.state == RunSession.State.FIGHTING:
		run.player_was_hit(false, source)


func test_nothing_is_written_while_the_run_goes_on() -> void:
	_tick(1.0)
	run.player_was_hit(false, EnemyCatalog.RUNNER)
	assert_eq(diary.records.size(), 0)


func test_a_defeat_tells_where_and_by_whom() -> void:
	_die_of(EnemyCatalog.RUNNER)
	assert_eq(diary.records.size(), 1)
	var record := diary.records[0]
	assert_eq(record.outcome, RunRecord.Outcome.DIED)
	assert_eq(record.chapter, ChapterCatalog.FADING_CATHEDRAL)
	assert_eq(record.sword, &"dawn")
	assert_eq(record.slain_by, EnemyCatalog.RUNNER)
	assert_eq(record.rooms.size(), 1)
	assert_eq(record.rooms[0].number, 1)
	assert_eq(record.rooms[0].layout, run.layout)


func test_hearts_are_counted_by_who_took_them() -> void:
	run.player_was_hit(false, EnemyCatalog.RUNNER)
	run.player_was_hit(true, EnemyCatalog.EMBER_GOLEM)
	_die_of(EnemyCatalog.RUNNER)
	assert_eq(
		diary.records[0].rooms[0].hearts_lost,
		{EnemyCatalog.RUNNER: 3, EnemyCatalog.EMBER_GOLEM: 2} as Dictionary[StringName, int])


func test_a_blocked_blow_costs_nothing() -> void:
	run.hearts.raise_shield()
	run.player_was_hit(false, EnemyCatalog.ARCHER)
	_die_of(EnemyCatalog.RUNNER)
	assert_does_not_have(diary.records[0].rooms[0].hearts_lost, EnemyCatalog.ARCHER)


func test_every_room_has_a_line_of_its_own() -> void:
	_tick(2.0)
	_win_room()
	_tick(5.0)
	run.enter_door()
	_tick(3.0)
	_die_of(EnemyCatalog.RUNNER)
	var rooms := diary.records[0].rooms
	assert_eq(rooms.map(func(room: RunRecord.RoomRecord) -> int: return room.number), [1, 2])
	assert_almost_eq(rooms[0].seconds, 2.0, 0.01, "the way to the door does not count")
	assert_almost_eq(rooms[1].seconds, 3.0, 0.01)


func test_a_victory_ends_with_the_boss() -> void:
	run.skip_to_boss()
	for kind in run.tick(0.15):
		run.add_enemy(1, kind)
	run.tick(BossStages.CHANGE_SECONDS)
	run.inventory.add(ItemCatalog.all()[0])
	chronicler.tick(1.0)
	while run.state == RunSession.State.FIGHTING:
		run.tick(BossStages.CHANGE_SECONDS)
		run.bomber_struck([1])
	var record := diary.records[0]
	assert_eq(record.outcome, RunRecord.Outcome.WON)
	assert_true(record.rooms.back().is_boss)
	assert_eq(record.slain_by, &"")
	assert_eq(record.items, [ItemCatalog.all()[0].id] as Array[StringName])


func test_a_run_left_behind_is_written_once_a_room_was_won() -> void:
	chronicler.leave()
	assert_eq(diary.records.size(), 0, "nothing has happened yet")
	_tick(1.0)
	_win_room()
	chronicler.leave()
	assert_eq(diary.records.size(), 1)
	assert_eq(diary.records[0].outcome, RunRecord.Outcome.LEFT)


func test_a_run_that_is_over_is_not_written_again() -> void:
	_die_of(EnemyCatalog.RUNNER)
	chronicler.leave()
	assert_eq(diary.records.size(), 1)


func test_the_diary_counts_critical_blows() -> void:
	run.critical_landed.emit()
	run.critical_landed.emit()
	_die_of(EnemyCatalog.RUNNER)
	assert_eq(diary.records[0].criticals, 2)
