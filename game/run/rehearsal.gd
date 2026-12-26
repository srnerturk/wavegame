class_name Rehearsal
extends Node3D
## Draws every effect once while the screen is dark. The graphics card prepares a light the first
## time it is drawn, and that would halt a fight for a moment.

signal over

## No computer should keep the player waiting longer; the tests hold it to that.
const LONGEST_SECONDS := 5.0
## They belong to scenes that are too long to rehearse.
const SCENE_SHADERS: Array[Shader] = [
	preload("res://game/cinematics/drawn_light.gdshader"), preload("res://game/cinematics/rising_sun.gdshader")]
## Second waves and scars follow a little after the blow.
const LAST_SECONDS := 0.7
const CROWD_RADIUS := 3.0
const REACH := 2.0
const REWARD_SIDE := 72.0
const CANDELABRUM := preload("res://game/rooms/candelabrum.tscn")
const WIND := preload("res://game/hazards/wind.tscn")

static var is_done := false
## Lights made on the spot forget what was prepared for them once the last of their kind is gone.
static var _kept: Dictionary[Material, bool] = {}

var _player: Player
var _swords: Array[SwordResource]
var _enemies: Array[Enemy] = []
var _special: SpecialEffect


static func create(player: Player, swords: Array[SwordResource]) -> Rehearsal:
	var rehearsal := Rehearsal.new()
	rehearsal._player = player
	rehearsal._swords = swords
	return rehearsal


## Without a window there is nothing to prepare.
static func is_due() -> bool:
	return not is_done and DisplayServer.get_name() != "headless"


## One thing in every frame, or preparing them all would look like a crash.
func play() -> void:
	position = _player.global_position
	for cue in _cues():
		cue.call()
		await get_tree().process_frame
		_keep_materials()
	await get_tree().create_timer(LAST_SECONDS, true, false, true).timeout
	_keep_materials()
	is_done = true
	over.emit()
	queue_free()


func _cues() -> Array[Callable]:
	var cues: Array[Callable] = []
	for index in EnemySpawner.SCENES.size():
		cues.append(_show_enemy.bind(index))
	cues.append(func() -> void: _enemies[0].freeze(1.0))
	cues.append(func() -> void: _enemies[1].burn(1.0))
	cues.append(func() -> void: BodyTint.lay_over(_enemies[2], Color.WHITE))
	cues.append(func() -> void: add_child(RemainsEffect.create(_enemies[3].give_up_body(), Vector2.RIGHT, Color.WHITE)))
	cues.append(func() -> void: add_child(Snowstorm.new()))
	for sword in _swords:
		var rules := sword.to_sword()
		cues.append(_show_blow.bind(rules.beam))
		cues.append(_gather.bind(sword.id, rules.special))
		cues.append(_release.bind(rules.special))
		cues.append(_show_second_move.bind(sword, rules.second_move))
	cues.append(_show_hit)
	cues.append(_show_numbers)
	cues.append(func() -> void: add_child(DashEffect.create(_player, Vector2.RIGHT)))
	cues.append(func() -> void: add_child(TrailEffect.create(Vector2.RIGHT)))
	cues.append(func() -> void: add_child(SoulLight.create(global_position + Vector3.RIGHT, func() -> void: pass)))
	cues.append(func() -> void: add_child(LightFlood.create(Room.USUAL_SIZE)))
	cues.append(func() -> void: add_child(DangerMark.new()))
	cues.append(_show_blow_mark)
	cues.append(_show_candle_maker)
	cues.append(_show_hollow_image)
	cues.append(func() -> void: add_child(CANDELABRUM.instantiate()))
	cues.append(_show_chain)
	cues.append(_show_wind)
	for element: Boon.Element in [Boon.Element.FIRE, Boon.Element.ICE, Boon.Element.SPARK]:
		cues.append(_show_element.bind(element))
	cues.append(_show_rare_boons)
	cues.append(_show_shots)
	cues.append(_show_rewards)
	for shader in SCENE_SHADERS:
		cues.append(_show_shader.bind(shader))
	return cues


func _show_element(element: Boon.Element) -> void:
	add_child(BoonEffect.touch(element, true))
	add_child(BoonEffect.blade(element, _placed(ArcBeam.new(REACH, 90.0, 0))))
	var swing := Swing.new([_placed(ArcBeam.new(REACH, 90.0, 0)), _placed(LineBeam.new(REACH, 0.6, 0))])
	add_child(BoonEffect.swing(element, swing, _player.relief))
	add_child(BoonEffect.path(element, Vector2.ZERO, Vector2.RIGHT))
	add_child(BoonEffect.flight(element))


func _show_rare_boons() -> void:
	add_child(BoonEffect.leap(Vector2.RIGHT * REACH))
	add_child(BoonEffect.ember_heart(REACH))
	add_child(BoonEffect.still_snow())
	add_child(BoonEffect.shadow_step(_player, global_position + Vector3.RIGHT))
	add_child(BoonEffect.crown_light(_player))
	add_child(BoonEffect.blessing(global_position + Vector3.RIGHT * REACH, _player))


func _show_shots() -> void:
	add_child(PistolShot.create(_placed(LineBeam.new(REACH, 0.4, 0, true)), 0))
	add_child(ReloadGlints.create(_player, LAST_SECONDS))


## The screen at the end of the run is where they belong, but the light is prepared here.
func _show_rewards() -> void:
	for celebrate: Callable in [RewardBurst.over, PistolForging.over]:
		var medal := Medal.of(LevelRewards.PISTOL, REWARD_SIDE)
		add_child(medal)
		celebrate.call(medal)


func _show_shader(shader: Shader) -> void:
	var sheet := MeshInstance3D.new()
	sheet.mesh = PlaneMesh.new()
	sheet.material_override = ShaderMaterial.new()
	(sheet.material_override as ShaderMaterial).shader = shader
	add_child(sheet)


func _show_chain() -> void:
	var chain := AnchorChain.new()
	add_child(chain)
	chain.reach(global_position + Vector3.UP, global_position + Vector3.RIGHT * REACH, false)


func _show_wind() -> void:
	var wind: Wind = WIND.instantiate()
	wind.closed_seconds = 0.0
	wind.warning_seconds = 0.0
	# It is only looked at, and pushes nobody.
	wind.collision_mask = 0
	add_child(wind)


func _show_enemy(index: int) -> void:
	var enemy: Enemy = EnemySpawner.SCENES.values()[index].instantiate()
	# It is only looked at: it neither walks nor strikes.
	enemy.process_mode = PROCESS_MODE_DISABLED
	enemy.prey = _player
	enemy.position = Ground.to_world(
		Vector2.from_angle(TAU * index / EnemySpawner.SCENES.size()) * CROWD_RADIUS)
	add_child(enemy)
	_enemies.append(enemy)


func _show_hollow_image() -> void:
	(_enemies[EnemySpawner.SCENES.keys().find(EnemyCatalog.MIRAGE)] as Mirage).is_seen_through = true


func _show_blow(beam: Beam) -> void:
	add_child(BeamEffect.create(_placed(beam), 0, 1.0))
	add_child(BeamEffect.create(_placed(beam), 0, 1.0).as_critical())


func _show_blow_mark() -> void:
	var mark := BlowMark.new()
	add_child(mark)
	var placed := _placed(ArcBeam.new(REACH, 90.0, 0))
	mark.announce(placed)
	add_child(BeamEffect.create(placed, 0, 1.0).as_hostile())


func _gather(sword_id: StringName, beam: Beam) -> void:
	_special = SpecialEffect.create(sword_id, beam, _player)
	add_child(_special)


func _release(beam: Beam) -> void:
	_special.release(_placed(beam))
	add_child(BeamEffect.create(_placed(beam), 0, 1.0).as_special())


## The knight's own blade leaves its trail meanwhile.
func _show_second_move(sword: SwordResource, move: SecondMove) -> void:
	var strike := SecondStrike.new(
		move, Ground.to_plane(global_position), Vector2.RIGHT, PhysicsWallProbe.new(get_world_3d()))
	for flight in strike.flights:
		add_child(LightCrescent.create(flight, _player.relief, 0, sword.model))
	_player.play_throw(Vector2.RIGHT, move.reach)


func _show_hit() -> void:
	add_child(BlastEffect.create(REACH, Color.WHITE))
	add_child(ShatterEffect.create(Vector2.RIGHT, Color.WHITE))
	add_child(LightningEffect.create(Vector2.RIGHT * REACH))
	var sparks := SparkEffect.try_create(get_tree(), Vector2.RIGHT, Color.WHITE, true)
	if sparks:
		add_child(sparks)


func _show_numbers() -> void:
	add_child(LeapingNumber.create("0123456789", HitNumbers.BLOW_SIZE, Color.WHITE, Vector2.RIGHT))
	add_child(LeapingNumber.create_framed("+0123456789×!", HitNumbers.POINTS_SIZE, Color.WHITE, Vector2.RIGHT))
	add_child(LeapingNumber.create_framed("0123456789!", HitNumbers.CRITICAL_SIZE, Color.WHITE, Vector2.RIGHT))


## Close enough that he begins to talk.
func _show_candle_maker() -> void:
	var maker := CandleMaker.create(TalkCatalog.small_talk()[0], _player)
	maker.position = Vector3.RIGHT * REACH
	add_child(maker)


func _placed(beam: Beam) -> PlacedBeam:
	return PlacedBeam.new(beam, Ground.to_plane(global_position), Vector2.RIGHT)


func _keep_materials() -> void:
	for shown: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		_keep(shown.material_override)
		_keep(shown.material_overlay)
		if "mesh" in shown and shown.mesh:
			for surface in (shown.mesh as Mesh).get_surface_count():
				_keep((shown.mesh as Mesh).surface_get_material(surface))


## Hand-written shaders stay loaded by themselves.
func _keep(material: Material) -> void:
	if material is BaseMaterial3D:
		_kept[material] = true
