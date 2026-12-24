extends GutTest
## Spells hold, burn and show what the rules say.

const RUN_SCENE := "res://game/run/run.tscn"

var prey: Node3D


func before_each() -> void:
	prey = Node3D.new()
	add_child_autofree(prey)


func after_each() -> void:
	Run._sword = null


func _enter_runner(distance: float) -> Enemy:
	var enemy: Enemy = load("res://game/enemies/runner.tscn").instantiate()
	enemy.prey = prey
	enemy.position = Vector3(distance, 0.0, 0.0)
	add_child_autofree(enemy)
	return enemy


func _shells(enemy: Enemy) -> int:
	return enemy.find_children("*", "FrostShell", true, false).size()


func _flames(enemy: Enemy) -> int:
	return enemy.find_children("*", "BurningFlames", true, false).size()


func test_a_frozen_enemy_stands_still_and_then_goes_on() -> void:
	var enemy := _enter_runner(5.0)
	await wait_seconds(0.8)
	enemy.freeze(0.5)
	assert_eq(_shells(enemy), 1)
	var place := enemy.global_position
	await wait_seconds(0.3)
	assert_eq(enemy.global_position, place)
	await wait_seconds(0.8)
	assert_lt(enemy.global_position.x, place.x)
	assert_eq(_shells(enemy), 0)


func test_a_frozen_enemy_does_not_strike() -> void:
	var enemy := _enter_runner(0.9)
	watch_signals(enemy)
	await wait_for_signal(enemy.attack_started, 2.0)
	enemy.freeze(1.0)
	await wait_seconds(0.7)
	assert_signal_not_emitted(enemy, "struck_prey")


func test_ice_that_is_renewed_does_not_pile_up() -> void:
	var enemy := _enter_runner(5.0)
	enemy.freeze(1.0)
	enemy.freeze(1.0)
	assert_eq(_shells(enemy), 1)


func test_flames_stay_on_an_enemy_as_long_as_it_burns() -> void:
	var enemy := _enter_runner(5.0)
	enemy.burn(0.3)
	assert_eq(_flames(enemy), 1)
	await wait_seconds(0.3 + BurningFlames.LIFE_SECONDS + 0.3)
	assert_eq(_flames(enemy), 0)


func test_a_wave_is_only_a_picture_and_ends(id: StringName = use_parameters([Spell.ICE_WAVE, Spell.FLAME_WAVE])) -> void:
	var spell := Spell.find(id)
	var effect := SpellEffect.create(
		SpellCast.new(spell, PlacedBeam.new(spell.area, Vector2.ZERO, Vector2.RIGHT), []))
	add_child(effect)
	await wait_process_frames(2)
	assert_eq(effect.find_children("*", "CollisionObject3D", true, false).size(), 0)
	await wait_seconds(SpellEffect.SECONDS + 0.2)
	assert_false(is_instance_valid(effect))


func test_the_screen_offers_every_spell_with_its_own_picture() -> void:
	var screen: SpellScreen = load("res://game/shop/spell_screen.tscn").instantiate()
	add_child_autofree(screen)
	assert_false(screen.visible)
	screen.open(Spell.all())
	assert_true(screen.visible)
	var cards := screen.get_node("%Cards").get_children()
	var pictures := cards.map(
		func(card: ItemCard) -> Texture2D: return (card.get_node("%Picture") as TextureRect).texture)
	assert_eq(pictures.size(), 2)
	assert_does_not_have(pictures, null)
	assert_ne(pictures[0], pictures[1])
	await wait_process_frames(3)
	assert_lte((screen.get_node("Center") as Control).get_combined_minimum_size().y, 1060.0)
	watch_signals(screen)
	(cards[1] as ItemCard).pressed.emit()
	assert_signal_emitted_with_parameters(screen, "chosen", [1])
	assert_false(screen.visible)


func test_the_seal_shows_a_spell_only_when_there_is_one() -> void:
	var run := RunSession.new(TestSwords.dawn(), FakeWalls.none(), ScriptedRandom.new())
	var hud: RunHud = load("res://game/hud/run_hud.tscn").instantiate()
	add_child_autofree(hud)
	var seal: SpellSeal = hud.get_node("Spell")
	hud.show_run(run, Color.CYAN)
	assert_false(seal.visible)
	run.spells.learn(Spell.find(Spell.FLAME_WAVE))
	hud.show_run(run, Color.CYAN)
	assert_true(seal.visible)
	assert_eq(seal.value, 1.0)
	run.spells.try_spend()
	hud.show_run(run, Color.CYAN)
	assert_eq(seal.value, 0.0)


func test_a_cast_in_the_run_freezes_and_shatters() -> void:
	var run: Run = load(RUN_SCENE).instantiate()
	add_child_autofree(run)
	run._on_sword_chosen(Run.SWORDS[0])
	run._session.spells.learn(Spell.find(Spell.ICE_WAVE))
	await wait_until(func() -> bool: return not run._enemies.is_empty(), 4.0)
	var enemy: Enemy = run._enemies.values()[0]
	enemy.global_position = run._player.global_position + Vector3(2.0, 0.0, 0.0)
	run._on_spell_requested()
	assert_eq(_shells(enemy), 1)
	run._player.aim = Vector2.RIGHT
	run._on_slash_requested()
	assert_false(run._enemies.has(enemy.get_instance_id()))


func test_a_cast_in_the_run_sets_fire_that_slays() -> void:
	var run: Run = load(RUN_SCENE).instantiate()
	add_child_autofree(run)
	run._on_sword_chosen(Run.SWORDS[0])
	run._session.spells.learn(Spell.find(Spell.FLAME_WAVE))
	run._player.is_protected = false
	await wait_until(func() -> bool: return not run._enemies.is_empty(), 4.0)
	var id: int = run._enemies.keys()[0]
	run._enemies[id].global_position = run._player.global_position + Vector3(3.0, 0.0, 0.0)
	run._player.aim = Vector2.RIGHT
	run._on_spell_requested()
	assert_eq(_flames(run._enemies[id]), 1)
	await wait_until(func() -> bool: return not run._enemies.has(id), 4.0)
	assert_false(run._enemies.has(id))
