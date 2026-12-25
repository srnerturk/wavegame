extends GutTest
## When a run offers boons, and what becomes of the choice.

const State := RunSession.State

var run: RunSession
var _next_id := 0


func before_each() -> void:
	_begin(BoonCatalog.basic())


func _begin(boons: Array[Boon], chapter := ChapterCatalog.first()) -> void:
	run = RunSession.new(
		TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new(), ItemCatalog.all(), chapter,
		Difficulty.at(1), null, boons)


func _clear_room() -> void:
	while run.state == State.FIGHTING:
		for kind in run.tick(0.15):
			_next_id += 1
			run.add_enemy(_next_id, kind)
			var target := ArenaSession.Target.new(_next_id, Vector2(1, 0), 0.4, Vector2.RIGHT)
			run.strike(Swing.single(ArcBeam.new(4.0, 120.0, 100, false), Vector2.ZERO, Vector2.RIGHT), [target])


func _go_on() -> void:
	run.enter_door()
	match run.state:
		State.LEARNING:
			run.choose_spell(0)
		State.SHOPPING:
			run.leave_shop()


func test_boons_are_offered_after_the_first_the_fourth_and_the_sixth_room() -> void:
	var rooms: Array[int] = []
	for i in 8:
		assert_false(run.offers_boon, "not while fighting")
		_clear_room()
		if run.offers_boon:
			rooms.append(run.room_number)
			assert_eq(run.boon_options.size(), 3)
			run.choose_boon(0)
		_go_on()
	assert_eq(rooms, [1, 4, 6] as Array[int])
	assert_true(run.is_boss_fight)
	assert_eq(run.boons.boons.size(), 3)


func test_the_chosen_one_is_owned_and_the_door_stays_open() -> void:
	_clear_room()
	var wanted := run.boon_options[1]
	run.choose_boon(1)
	assert_true(run.boons.has(wanted.id))
	assert_false(run.offers_boon)
	assert_eq(run.boon_options.size(), 0)
	assert_eq(run.state, State.DOOR_OPEN)
	run.choose_boon(0)
	assert_eq(run.boons.boons.size(), 1, "only one of them")


func test_whoever_leaves_without_choosing_gets_nothing() -> void:
	_clear_room()
	run.enter_door()
	assert_false(run.offers_boon)
	run.choose_boon(0)
	assert_eq(run.boons.boons.size(), 0)


func test_nothing_is_offered_when_no_boon_is_open() -> void:
	_begin([])
	_clear_room()
	assert_false(run.offers_boon)


func test_the_prologue_has_no_boons() -> void:
	_begin(BoonCatalog.basic(), ChapterCatalog.find(ChapterCatalog.CRYPT))
	run._survive_room()
	assert_eq(run.state, State.DOOR_OPEN)
	assert_false(run.offers_boon)
