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


func test_the_boss_keeps_its_own_hall() -> void:
	run._session.skip_to_boss()
	run._enter_room()
	assert_eq(run._room.size, Vector2(20, 14))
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
