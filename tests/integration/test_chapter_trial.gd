extends GutTest
## A real run through the second chapter.

var run: Run


func before_each() -> void:
	Run._sword = Run.SWORDS[0]
	Run._is_chapter_trial = true
	run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	await wait_physics_frames(3)


func after_each() -> void:
	Run._sword = null
	Run._is_chapter_trial = false
	Engine.time_scale = 1.0
	ReliefMap.publish(Relief.new(), Vector2.ONE)


func test_the_fight_takes_place_in_the_large_hall() -> void:
	assert_eq(run._room.size, Vector2(30, 20))
	assert_false(run._room.relief.is_flat)
	assert_eq(run._player.relief, run._room.relief)


func test_the_commander_waits_in_a_yard_of_his_own() -> void:
	run._session.skip_to_boss()
	run._enter_room()
	assert_eq(run._session.layout, &"commander_yard")
	assert_true(run._player.relief.is_flat)


func test_a_slain_soldier_stands_as_a_statue_until_it_is_broken() -> void:
	run._session.fight.add_enemy(900, EnemyCatalog.find(EnemyCatalog.FROZEN_SOLDIER))
	var soldier: Enemy = EnemySpawner.SCENES[EnemyCatalog.FROZEN_SOLDIER].instantiate()
	soldier.prey = run._player
	soldier.position = Vector3(3, 0, 5)
	run.add_child(soldier)
	run._enemies[900] = soldier
	run._show_strike(run._session.fight.damage_enemies([900], 10), 0)
	assert_eq(soldier.find_children("*", "FrostShell", true, false).size(), 1)
	assert_true(run._enemies.has(900))
	run._show_strike(run._session.fight.damage_enemies([900], 10), 0)
	assert_false(run._enemies.has(900))


func test_the_bell_wakes_a_statue_before_its_time() -> void:
	run._spawner.spawn([EnemyCatalog.FROZEN_SOLDIER, EnemyCatalog.BELL_RINGER] as Array[StringName])
	var ids := run._enemies.keys()
	var soldier := run._enemies[ids[-2]]
	var ringer: BellRinger = run._enemies[ids[-1]]
	run._show_strike(run._session.fight.damage_enemies([ids[-2]], 10), 0)
	assert_not_null(soldier._ice)
	ringer.bell_rung.emit()
	await wait_physics_frames(2)
	assert_null(soldier._ice)
	assert_eq(run._session.fight.frozen_seconds_of(ids[-2]), 0.0)


## A trial counts every scene as known, but whoever tries a chapter out wants to see them.
func test_trying_out_the_chapter_in_the_game_itself_tells_its_opening() -> void:
	var before := get_tree().current_scene
	Run._sword = null
	var game: Run = load("res://game/run/run.tscn").instantiate()
	game.tree_entered.connect(func() -> void: get_tree().current_scene = game)
	get_tree().root.add_child(game)
	var story: StoryStage = game.get_node("StoryStage")
	assert_true(story.is_telling)
	get_tree().current_scene = before
	game.free()
