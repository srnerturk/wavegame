extends GutTest
## Every effect is drawn once in the dark, so that none has to be prepared in the middle of a fight.

var player: Player
var rehearsal: Rehearsal


func before_each() -> void:
	var camera := Camera3D.new()
	camera.current = true
	camera.position = Vector3(0.0, 8.0, 8.0)
	camera.rotation_degrees.x = -45.0
	add_child_autofree(camera)
	player = load("res://game/player/player.tscn").instantiate()
	add_child_autofree(player)
	player.equip(Run.SWORDS[0])
	player.set_active(false)
	rehearsal = Rehearsal.create(player, Run.SWORDS)
	add_child(rehearsal)


func after_each() -> void:
	Rehearsal.is_done = false
	if is_instance_valid(rehearsal):
		rehearsal.free()
	Run._sword = null
	Run._level = 1


## Every kind of effect that entered the tree, by the name of its class.
func _watch(seen: Dictionary) -> void:
	var note := func(node: Node) -> void:
		if rehearsal and rehearsal.is_ancestor_of(node) and node.get_script():
			seen[(node.get_script() as Script).get_global_name()] = true
	get_tree().node_added.connect(note)
	rehearsal.tree_exiting.connect(func() -> void: get_tree().node_added.disconnect(note))


func test_every_effect_of_a_fight_is_rehearsed() -> void:
	var seen := {}
	_watch(seen)
	rehearsal.play()
	assert_true(await wait_for_signal(rehearsal.over, Rehearsal.LONGEST_SECONDS))
	for wanted: String in [
		"BeamEffect", "BlastEffect", "ShatterEffect", "SparkEffect", "DashEffect", "TrailEffect", "LightCrescent", "RemainsEffect",
		"LightningEffect", "SoulLight", "LightFlood", "LeapingNumber", "DangerMark", "GroundScar", "ScreenRipple",
		"SunriseEffect", "HorizonEffect", "SunfallEffect", "ThousandCutsEffect", "CometTailEffect",
		"FrostShell", "BurningFlames", "EmberGolem", "DawnlessCommander", "Snowstorm", "CandleMaker", "SpeechBubble",
		"CrownedKing", "AnchorChain", "Wind",
		"ElementTouch", "ElementBlade", "ElementSwing", "ElementPath", "ElementFlight", "SparkLeap", "EmberHeartEffect", "StillSnowEffect",
		"ShadowStepEffect", "LightCrown", "BlessingEffect", "PistolShot", "RewardBurst", "PistolForging", "ReloadGlints", "MeridianEffect",
	]:
		assert_has(seen, wanted)


func test_the_shaders_of_the_last_scenes_are_rehearsed() -> void:
	var seen: Array[String] = []
	var note := func(node: Node) -> void:
		if node is MeshInstance3D and node.material_override is ShaderMaterial:
			seen.append((node.material_override as ShaderMaterial).shader.resource_path.get_file())
	get_tree().node_added.connect(note)
	rehearsal.play()
	await wait_for_signal(rehearsal.over, Rehearsal.LONGEST_SECONDS)
	get_tree().node_added.disconnect(note)
	assert_has(seen, "drawn_light.gdshader")
	assert_has(seen, "rising_sun.gdshader")


func test_nothing_is_left_of_it_and_the_player_stays_the_same() -> void:
	var place := player.global_position
	var others := get_child_count()
	rehearsal.play()
	await wait_for_signal(rehearsal.over, Rehearsal.LONGEST_SECONDS)
	await wait_process_frames(2)
	assert_false(is_instance_valid(rehearsal))
	assert_eq(get_child_count(), others - 1)
	assert_eq(player.global_position, place)
	assert_true(Rehearsal.is_done)


func test_the_fight_waits_in_the_dark_until_it_is_over() -> void:
	rehearsal.free()
	Run._sword = Run.SWORDS[0]
	var run: Run = load("res://game/run/run.tscn").instantiate()
	add_child_autofree(run)
	var cover: ColorRect = run.get_node("Fade/Cover")
	run._rehearse()
	assert_eq(cover.color.a, 1.0)
	assert_true((run.get_node("Fade/%Note") as Label).visible)
	assert_false(run.is_physics_processing())
	await wait_seconds(Rehearsal.LONGEST_SECONDS)
	assert_true(run.is_physics_processing())
	assert_eq(cover.color.a, 0.0)
	assert_false((run.get_node("Fade/%Note") as Label).visible)
