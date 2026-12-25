class_name Run
extends Node3D
## Wires the run's rules to the scene: input goes in, reports come out as feedback.

const LAYOUTS: Dictionary[StringName, PackedScene] = {
	&"open_hall": preload("res://game/rooms/open_hall.tscn"),
	&"pillars": preload("res://game/rooms/pillars.tscn"),
	&"split_hall": preload("res://game/rooms/split_hall.tscn"),
	&"spike_cross": preload("res://game/rooms/spike_cross.tscn"),
	&"spike_lanes": preload("res://game/rooms/spike_lanes.tscn"),
	&"flame_gates": preload("res://game/rooms/flame_gates.tscn"),
	&"flame_pillars": preload("res://game/rooms/flame_pillars.tscn"),
	&"flame_corridor": preload("res://game/rooms/flame_corridor.tscn"),
	&"fire_wheel": preload("res://game/rooms/fire_wheel.tscn"),
	&"twin_wheels": preload("res://game/rooms/twin_wheels.tscn"),
	&"rampart_terrace": preload("res://game/rooms/rampart_terrace.tscn"),
	&"grand_stairs": preload("res://game/rooms/grand_stairs.tscn"),
	&"spiked_yard": preload("res://game/rooms/spiked_yard.tscn"),
	&"frozen_yard": preload("res://game/rooms/frozen_yard.tscn"),
	&"frozen_stairs": preload("res://game/rooms/frozen_stairs.tscn"),
	&"icicle_walk": preload("res://game/rooms/icicle_walk.tscn"),
	&"guarded_dais": preload("res://game/rooms/guarded_dais.tscn"),
	&"last_watch": preload("res://game/rooms/last_watch.tscn"),
	&"commander_yard": preload("res://game/rooms/commander_yard.tscn"),
}
const LOOKS: Dictionary[StringName, ChapterLook] = {
	ChapterCatalog.FADING_CATHEDRAL: preload("res://content/chapters/fading_cathedral.tres"),
	ChapterCatalog.FROZEN_RAMPARTS: preload("res://content/chapters/frozen_ramparts.tres"),
}
const SWORDS: Array[SwordResource] = [
	preload("res://content/swords/safak.tres"),
	preload("res://content/swords/mizrak_isigi.tres"),
	preload("res://content/swords/gunes_cekici.tres"),
	preload("res://content/swords/ikiz_hancer.tres"),
	preload("res://content/swords/isik_kamcisi.tres"),
]
const HIT_FREEZE := 0.03
const CRITICAL_FREEZE := 0.08
const FINISHER_FREEZE := 0.06
const DEATH_FREEZE := 0.25
const HIT_SHAKE := 0.05
const FINISHER_SHAKE := 0.15
const HURT_SHAKE := 0.2
const SCORE_HEIGHT := 1.6
const SHATTER_HEIGHT := 0.7
const BEAM_HEIGHT := 0.6
const REFLECTION_DELAY := 0.05
const REFLECTION_FLASH_RADIUS := 0.8
## Long enough to see the knight fall.
const DEFEAT_PAUSE_SECONDS := 1.5
const STEEL_COLOR := Color(0.8, 0.9, 1.0)
const CURSE_COLOR := Color(0.6, 0.3, 1.0)
const SPARKS := 5
const THREAT_GROUP := "threats"
const ECHO_DELAY := 0.3
const TRAIL_REACH := 0.5
const SPECIAL_SECONDS := 0.8
const SPECIAL_TIME_SCALE := 0.3
const SPECIAL_WINDUP_SECONDS := SpecialEffect.WINDUP_SECONDS
const SPECIAL_SHAKE := 0.45
const SPECIAL_FREEZE := 0.12
const ROOM_END_SECONDS := 0.8
const ROOM_END_TIME_SCALE := 0.4
const ICE_SHARDS := 20
const DODGE_SECONDS := 0.5
const DODGE_TIME_SCALE := 0.3
const PULL_REACH := 8.0
const PULL_NEAREST := 2.0
## In game time, which runs slow during a special attack.
const PULL_SPEED := 60.0
## Where the player's own progress is kept.
const SAVE_PATH := "user://progress.json"
const DIARY_PATH := "user://diary.jsonl"
## What the player is hurt by when it is no enemy.
const TRAP := &"trap"
## About what a run has collected by the time it meets the boss.
const TRIAL_ITEMS := 6

## Survives reloading the scene, so a new run starts with the same sword.
static var _sword: SwordResource
## Chosen in the menu, and kept from run to run like the sword.
static var _chapter := ChapterCatalog.FADING_CATHEDRAL
static var _level := 1
## For trying out the boss without the rooms before it. Only in debug builds.
static var _is_boss_trial := false
## For trying out the second chapter before it is unlocked. Only in debug builds.
static var _is_chapter_trial := false
## For trying out a level before it is open. Only in debug builds.
static var _is_level_trial := false
## For trying out every sword and item without touching the player's progress. Only in debug builds.
static var _is_everything_open := false

## Set it before the run enters the tree to keep progress somewhere else.
var progress_store: ProgressStore
## Likewise for what is written down about a run.
var run_diary: RunDiary
## Decides which blows are critical. Its own, so that rooms and shops do not depend on how often one strikes.
var fortune: RandomSource = EngineRandomSource.new(randi())

var _session: RunSession
var _progress: Progress
var _tracker: ProgressTracker
var _chronicler: RunChronicler
var _room: Room
var _enemies: Dictionary[int, Enemy] = {}
var _boss: Boss
var _are_doors_open := false
var _is_pulling := false
var _special_effect: SpecialEffect
var _struck_by_dash: Dictionary[int, bool] = {}

@onready var _player: Player = $Player
@onready var _spawner: EnemySpawner = $EnemySpawner
@onready var _camera: IsoCamera = $IsoCamera
@onready var _camera_shake: CameraShake = $IsoCamera/CameraShake
@onready var _time: TimeControl = $TimeControl
@onready var _special_stage: SpecialStage = $SpecialStage
@onready var _boss_stage: BossStage = $BossStage
@onready var _story: StoryStage = $StoryStage
@onready var _sword_screen: SwordSelectScreen = $SwordSelectScreen
@onready var _hud: RunHud = $RunHud
@onready var _shop_screen: ShopScreen = $ShopScreen
@onready var _reward_screen: RewardScreen = $RewardScreen
@onready var _spell_screen: SpellScreen = $SpellScreen
@onready var _end_screen: RunEndScreen = $RunEndScreen
@onready var _pause_screen: PauseScreen = $PauseScreen
@onready var _fade: Fade = $Fade
@onready var _sounds: RunSounds = $Sounds


func _ready() -> void:
	progress_store = _choose_store()
	run_diary = _choose_diary()
	_progress = progress_store.load_progress()
	_player.slash_requested.connect(_on_slash_requested)
	_player.special_requested.connect(_on_special_requested)
	_player.spell_requested.connect(_on_spell_requested)
	_player.dash_started.connect(_on_dash_started)
	_player.dashed.connect(_on_player_dashed)
	_spawner.spawned.connect(_on_enemy_spawned)
	_sword_screen.chosen.connect(_on_sword_chosen)
	_shop_screen.left.connect(_on_shop_left)
	_reward_screen.chosen.connect(_on_reward_chosen)
	_spell_screen.chosen.connect(_on_spell_chosen)
	_end_screen.retried.connect(_restart)
	_end_screen.sword_change_requested.connect(_change_sword)
	_end_screen.menu_requested.connect(_go_to_menu)
	_sword_screen.cancelled.connect(_go_to_menu)
	_pause_screen.restart_requested.connect(_restart)
	_pause_screen.menu_requested.connect(_go_to_menu)
	_boss_stage.over.connect(_on_boss_gone)
	_boss_stage.burst.connect(_sounds.boss_burst)
	_story.heard.connect(_sounds.scene_heard)
	_sounds.follow_screens(_sword_screen, _shop_screen, _reward_screen, _spell_screen)
	_story.prepare(_progress, progress_store)
	# Whoever tries out a boss or a chapter in the game itself wants to see its scenes too.
	_story.repeats = (_is_boss_trial or _is_chapter_trial) and get_tree().current_scene == self
	if _sword:
		_start_run()
	else:
		_hold_still()
		_story.tell_opening(_choose_chapter().id, _wait_for_sword)


## Only the game itself, started as such, touches the player's own progress.
func _choose_store() -> ProgressStore:
	if _is_boss_trial or _is_chapter_trial or _is_level_trial or _is_everything_open:
		return MemoryProgressStore.new()
	if progress_store:
		return progress_store
	if get_tree().current_scene == self:
		return JsonProgressStore.new(SAVE_PATH)
	return MemoryProgressStore.new()


## Only what is played for real is worth writing down.
func _choose_diary() -> RunDiary:
	if run_diary:
		return run_diary
	return JsonRunDiary.new(DIARY_PATH) if progress_store is JsonProgressStore else MemoryRunDiary.new()


func _hold_still() -> void:
	set_process(false)
	set_physics_process(false)
	_player.set_active(false)


func _go_on() -> void:
	set_process(true)
	set_physics_process(true)


func _wait_for_sword() -> void:
	Music.play(MusicPlayer.Mood.CALM, _choose_chapter().id)
	_sword_screen.open(SWORDS, _progress)


func _on_sword_chosen(sword: SwordResource) -> void:
	_sword = sword
	_go_on()
	_start_run()


func _start_run() -> void:
	_session = RunSession.new(
		_sword.to_sword(), PhysicsWallProbe.new(get_world_3d()), EngineRandomSource.new(randi()),
		_progress.unlocked_items(), _choose_chapter(), Difficulty.at(_level), fortune
	)
	_spawner.pace = _session.difficulty.speed_factor
	_pause_screen.show_place(_session.chapter, _session.difficulty)
	_special_stage.wear(LOOKS[_session.chapter.id])
	_tracker = ProgressTracker.new(_session, _progress, progress_store)
	_tracker.goal_reached.connect(_on_goal_reached)
	_tracker.run_began()
	_chronicler = RunChronicler.new(_session, _sword.id, run_diary)
	_player.equip(_sword)
	if _is_boss_trial:
		_prepare_boss_trial()
	_enter_room()
	if _level > 1:
		_hud.announce(tr("LEVEL_NUMBER") % _level)


static func level_after(level: int) -> int:
	return level % Difficulty.HIGHEST + 1


func _choose_chapter() -> Chapter:
	return ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS if _is_chapter_trial else _chapter)


func _prepare_boss_trial() -> void:
	var items := ItemCatalog.all()
	items.shuffle()
	for item: Item in items.slice(0, TRIAL_ITEMS):
		_session.inventory.add(item)
	_session.spells.learn(Spell.all().pick_random())
	_session.skip_to_boss()


func _physics_process(delta: float) -> void:
	_spawner.spawn(_session.tick(delta))
	_chronicler.tick(delta)
	_burn_enemies(delta)
	if _is_pulling:
		_pull_enemies(delta)


func _process(_delta: float) -> void:
	_hud.show_run(_session, BeamEffect.rim_color(_session.fight.tier))
	_hud.show_dash(_player.dash_ratio)
	_show_light()
	_player.is_charged = _session.is_counter_ready
	_sounds.watch(_session)


## The room lights up as it is won, and the knight's own light makes up for the dark.
func _show_light() -> void:
	var awakening := _room.awakening
	awakening.follow(_session.room_progress)
	awakening.hush = _special_stage.stage_light
	awakening.blaze = float(_session.fight.tier) / (BeamEffect.CORE_COLORS.size() - 1)
	_special_stage.room_light = awakening.light_share
	_player.lantern = 1.0 - minf(awakening.brightness, _special_stage.stage_light)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_pause()
	elif event.is_action_pressed("restart") and OS.is_debug_build():
		_restart()
	elif event.is_action_pressed("boss_trial") and OS.is_debug_build():
		_is_boss_trial = not _is_boss_trial
		_restart()
	elif event.is_action_pressed("chapter_trial") and OS.is_debug_build():
		_is_chapter_trial = not _is_chapter_trial
		_restart()
	elif event.is_action_pressed("level_trial") and OS.is_debug_build():
		_is_level_trial = true
		_level = level_after(_level)
		_restart()
	elif event.is_action_pressed("open_everything") and OS.is_debug_build():
		_is_everything_open = not _is_everything_open
		_change_sword()


## A new run, the menu and closing the game all lead through here.
func _exit_tree() -> void:
	if _chronicler:
		_chronicler.leave()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		_pause()


## There is nothing to hold still while a sword is chosen and after the last room.
func _pause() -> void:
	if (_session or _story.is_telling) and not _end_screen.visible and not _pause_screen.visible:
		_pause_screen.open()


func _go_to_menu() -> void:
	_sword = null
	_is_boss_trial = false
	_is_chapter_trial = false
	_is_level_trial = false
	get_tree().change_scene_to_file(MainMenu.PATH)


func _restart() -> void:
	get_tree().reload_current_scene()


func _change_sword() -> void:
	_sword = null
	_restart()


func _enter_room() -> void:
	if _room:
		_room.queue_free()
	_room = LAYOUTS[_session.layout].instantiate()
	_room.left.connect(_on_room_left)
	_room.chest_opened.connect(_on_chest_opened)
	_room.player_struck.connect(_hurt_player.bind(TRAP))
	_room.enemies_struck.connect(_on_enemies_struck)
	_are_doors_open = false
	add_child(_room)
	_room.awakening.fall_dark()
	ReliefMap.publish(_room.relief, _room.size)
	_spawner.move_into(_room)
	_player.relief = _room.relief
	_sounds.follow_hazards(_room.hazards)
	_player.place_at(_room.entrance())
	_player.set_dash_cooldown(_session.dash_cooldown_seconds)
	_player.set_active(true)
	_camera.snap()
	if _session.is_room_cursed:
		_hud.announce("CURSED_ROOM")
	if _session.is_boss_fight:
		_meet_boss()


func _meet_boss() -> void:
	_hold_still()
	_story.tell_entrance(_session.chapter.id, _room, _go_on, _begin_boss_fight)


func _begin_boss_fight() -> void:
	_player.set_active(true)
	if _boss:
		_boss.stay(BossStages.CHANGE_SECONDS - Enemy.EMERGE_SECONDS)


func _on_chest_opened() -> void:
	_hud.show_found(_session.open_chest())
	_sounds.chest_opened()
	_camera_shake.shake(FINISHER_SHAKE)
	_add_effect(
		BlastEffect.create(CursedChest.REACH, CURSE_COLOR), _room.chest_place() + Vector3.UP * BEAM_HEIGHT)


func _on_room_left(through_hard_door: bool) -> void:
	_player.set_active(false)
	_fade.through(func() -> void:
		_session.enter_door(through_hard_door)
		_show_next_step())


func _on_shop_left(is_hard: bool) -> void:
	_fade.through(func() -> void:
		_session.leave_shop(is_hard)
		_show_next_step())


func _on_reward_chosen(index: int) -> void:
	_fade.through(func() -> void:
		_session.choose_reward(index)
		_show_next_step())


func _on_spell_chosen(index: int) -> void:
	_fade.through(func() -> void:
		_session.choose_spell(index)
		_show_next_step())


func _show_next_step() -> void:
	match _session.state:
		RunSession.State.FIGHTING:
			_enter_room()
		RunSession.State.SHOPPING:
			_shop_screen.open(
				_session.shop, _session.wallet, _session.offers_hard_door, _session.spells.spell)
		RunSession.State.REWARD:
			_reward_screen.open(_session.reward, _session.spells.spell)
		RunSession.State.LEARNING:
			_spell_screen.open(_session.spell_options)
		RunSession.State.ENDED:
			_show_result()


func _show_result() -> void:
	_end_screen.show_result(_session, _tracker)


func _on_goal_reached(goal: Goal) -> void:
	_hud.show_unlocked(goal)
	_sounds.goal_reached()


func _on_enemy_spawned(enemy: Enemy, kind: StringName) -> void:
	var id := enemy.get_instance_id()
	_enemies[id] = enemy
	_session.add_enemy(id, kind)
	_sounds.follow(enemy, kind)
	enemy.struck_prey.connect(_hurt_player.bind(kind))
	enemy.threat_released.connect(_on_threat_released.bind(kind))
	if enemy is Bomber:
		(enemy as Bomber).exploded.connect(_on_bomber_exploded.bind(enemy))
	elif enemy is BellRinger:
		(enemy as BellRinger).bell_rung.connect(_on_bell_rung.bind(enemy))
	elif enemy is Boss:
		_boss = enemy
		_boss.prey_crushed.connect(_hurt_player.bind(kind, true))
		_boss.guards_called.connect(func() -> void: _spawner.spawn(_session.call_guards()))
		_boss_stage.enter(_boss, kind)
		if _story.is_telling:
			_boss.stay(BossEntrance.ROAR_SECONDS)


func _on_threat_released(threat: Threat, kind: StringName) -> void:
	threat.add_to_group(THREAT_GROUP)
	threat.relief = _room.relief
	threat.struck_prey.connect(_hurt_player.bind(kind))
	_room.add_child(threat)
	_sounds.follow_threat(threat)


func _on_enemies_struck(ids: Array[int]) -> void:
	_show_hits(_session.hazard_struck(ids), _session.fight.tier)


func _on_bell_rung(ringer: Enemy) -> void:
	_add_effect(
		BlastEffect.create(BellRinger.WAVE_RADIUS, SpellEffect.ICE),
		ringer.global_position + Vector3.UP * BEAM_HEIGHT
	)
	for id in _session.fight.wake_statues():
		_enemies[id].thaw()


func _on_bomber_exploded(bomber: Enemy) -> void:
	var center := Ground.to_plane(bomber.global_position)
	_add_effect(
		BlastEffect.create(Bomber.BLAST_RADIUS, BlastEffect.DANGER_COLOR),
		_room.relief.on_ground(center, BEAM_HEIGHT)
	)
	_camera_shake.shake(FINISHER_SHAKE)
	var id := bomber.get_instance_id()
	_enemies.erase(id)
	bomber.queue_free()
	if center.distance_to(Ground.to_plane(_player.global_position)) <= Bomber.BLAST_RADIUS:
		_hurt_player(EnemyCatalog.BOMBER)
	var victims := _find_enemies_within(center, Bomber.BLAST_RADIUS)
	_show_hits(_session.bomber_struck(victims), _session.fight.tier)
	_session.enemy_expired(id)
	_open_doors_if_cleared()


func _find_enemies_within(center: Vector2, radius: float) -> Array[int]:
	var ids: Array[int] = []
	for id in _enemies:
		var enemy := _enemies[id]
		if center.distance_to(Ground.to_plane(enemy.global_position)) <= radius + enemy.body_radius:
			ids.append(id)
	return ids


func _hurt_player(source: StringName, is_heavy := false) -> void:
	if _session.state != RunSession.State.FIGHTING or not _player.try_hurt():
		return
	var outcome := _session.player_was_hit(is_heavy, source)
	_hud.show_hit(outcome)
	_sounds.player_struck(outcome)
	_camera_shake.shake(HURT_SHAKE)
	if outcome == Hearts.Outcome.DIED:
		_lose()


func _lose() -> void:
	_time.freeze(DEATH_FREEZE)
	_player.fall()
	_spawner.freeze_all()
	_shatter(_player.global_position, Vector2.ZERO, BeamEffect.core_color(0))
	create_tween().tween_callback(_show_result).set_delay(DEFEAT_PAUSE_SECONDS)


func _on_slash_requested() -> void:
	var tier := _session.fight.tier
	if _session.is_counter_ready:
		tier = BeamEffect.CORE_COLORS.size() - 1
	var swing := _session.fight.try_swing(Ground.to_plane(_player.global_position), _player.aim)
	if swing == null:
		return
	_player.clear_slash_request()
	_release(swing, tier)
	var echo := _session.echo_of(swing)
	if echo:
		create_tween().tween_callback(_release_echo.bind(echo, tier)).set_delay(ECHO_DELAY)


## The fight may have ended since the finisher.
func _release_echo(echo: Swing, tier: int) -> void:
	if _session.state == RunSession.State.FIGHTING:
		_release(echo, tier)


func _release(swing: Swing, tier: int) -> void:
	_show_swing(swing, tier)
	_show_report(_session.strike(swing, _targets()), tier)


func _on_special_requested() -> void:
	if _session.state != RunSession.State.FIGHTING or not _session.is_special_ready:
		return
	if _player.is_protected:
		return
	_player.is_protected = true
	_is_pulling = _session.pulls_before_special
	_time.slow(SPECIAL_SECONDS, SPECIAL_TIME_SCALE)
	_player.play_gather()
	_special_stage.dim()
	_sounds.special_started(_is_pulling)
	_special_effect = SpecialEffect.create(_sword.id, _sword.to_sword().special, _player)
	add_child(_special_effect)
	_hud.announce_special("SWORD_%s_SPECIAL" % String(_sword.id).to_upper())
	var tween := create_tween().set_ignore_time_scale(true)
	tween.tween_callback(_release_special).set_delay(SPECIAL_WINDUP_SECONDS)
	tween.tween_callback(_end_special).set_delay(SPECIAL_SECONDS - SPECIAL_WINDUP_SECONDS)


func _release_special() -> void:
	_is_pulling = false
	var origin := Ground.to_plane(_player.global_position)
	var swing := _session.try_special(origin, _player.aim)
	var tier := BeamEffect.CORE_COLORS.size() - 1
	_player.play_finisher()
	_add_effect(
		BeamEffect.create(swing.main, tier, 1.0).as_special(), _room.relief.on_ground(origin)
	)
	_special_effect.release(swing.main)
	_room.haze.follow_blow(swing.main)
	_sounds.special_released(_sword.id)
	_time.freeze(SPECIAL_FREEZE)
	_camera_shake.shake(SPECIAL_SHAKE)
	_show_strike(_session.strike(swing, _targets()), tier)


func _end_special() -> void:
	_player.is_protected = false
	_special_stage.restore()
	_sounds.special_ended()


func _on_spell_requested() -> void:
	if _player.is_protected:
		return
	var origin := Ground.to_plane(_player.global_position)
	var cast := _session.try_cast(origin, _player.aim, _targets())
	if cast == null:
		return
	_player.play_cast(cast.spell.id)
	_sounds.spell_cast(cast.spell.id)
	_camera_shake.shake(FINISHER_SHAKE)
	_add_effect(SpellEffect.create(cast), _room.relief.on_ground(origin))
	for id in cast.enemy_ids:
		match cast.spell.id:
			Spell.ICE_WAVE:
				_enemies[id].freeze(_session.fight.frozen_seconds_of(id))
			Spell.FLAME_WAVE:
				_enemies[id].burn(Burn.SECONDS)


func _burn_enemies(delta: float) -> void:
	var report := _session.burn(delta, _targets())
	if not (report.hits.is_empty() and report.caught_fire.is_empty()):
		_show_strike(report, _session.fight.tier)


func _pull_enemies(delta: float) -> void:
	var center := Ground.to_plane(_player.global_position)
	for id in _find_enemies_within(center, PULL_REACH):
		_enemies[id].pull_towards(center, PULL_NEAREST, PULL_SPEED * delta)


func _on_dash_started(direction: Vector2) -> void:
	_struck_by_dash.clear()
	_session.dash_began()
	_sounds.dash()
	add_child(DashEffect.create(_player, direction))
	if not _player.is_protected and _is_harm_close():
		_reward_dodge()


func _is_harm_close() -> bool:
	var dangers: Array = _enemies.values() + get_tree().get_nodes_in_group(THREAT_GROUP)
	return dangers.any(func(danger: Node3D) -> bool:
		return danger.is_about_to_strike(CounterBlow.LAST_MOMENT_SECONDS))


func _reward_dodge() -> void:
	_session.dodge_perfectly()
	_time.slow(DODGE_SECONDS, DODGE_TIME_SCALE)
	add_child(ScreenRipple.create(_player.global_position))
	_hud.announce("PERFECT_DODGE")
	_sounds.perfect_dodge()


func _on_player_dashed(from: Vector2, to: Vector2) -> void:
	if not _session.has_light_trail or from.is_equal_approx(to):
		return
	_add_effect(
		TrailEffect.create(to - from, _session.is_trail_burning), _room.relief.on_ground((from + to) / 2.0, 0.04))
	var ids: Array[int] = []
	for id in _find_enemies_within(to, TRAIL_REACH):
		if not _struck_by_dash.has(id):
			_struck_by_dash[id] = true
			ids.append(id)
	_show_hits(_session.trail_struck(ids), _session.fight.tier)


func _targets() -> Array[ArenaSession.Target]:
	var targets: Array[ArenaSession.Target] = []
	for id in _enemies:
		var enemy := _enemies[id]
		var place := Ground.to_plane(enemy.global_position)
		targets.append(ArenaSession.Target.new(id, place, enemy.body_radius, enemy.facing))
	return targets


func _show_swing(swing: Swing, tier: int) -> void:
	var sweep_sign := _player.play_swing(_session.fight.swing_step, swing.main.beam.reach)
	_sounds.swing(_sword.id, swing)
	for placed in swing.beams:
		_room.haze.follow_blow(placed)
		var is_reflected := placed.origin != swing.main.origin
		var delay := REFLECTION_DELAY if is_reflected else 0.0
		var place := _room.relief.on_ground(placed.origin)
		var effect := BeamEffect.create(placed, tier, sweep_sign, delay)
		_add_effect(effect.as_critical() if swing.is_critical else effect, place)
		if is_reflected:
			_add_effect(
				BlastEffect.create(REFLECTION_FLASH_RADIUS, BeamEffect.rim_color(tier)),
				place + Vector3.UP * BEAM_HEIGHT
			)


func _show_report(report: StrikeReport, tier: int) -> void:
	if report.hits.is_empty():
		return
	var is_mighty := report.is_finisher or report.is_critical
	if report.is_critical:
		_time.freeze(CRITICAL_FREEZE)
	else:
		_time.freeze(FINISHER_FREEZE if report.is_finisher else HIT_FREEZE)
	_camera_shake.shake(FINISHER_SHAKE if is_mighty else HIT_SHAKE)
	_sounds.slash_landed(report, tier)
	_show_strike(report, tier)


func _show_strike(report: StrikeReport, tier: int) -> void:
	for link in report.chain_links:
		_add_effect(
			LightningEffect.create(link.to - link.from), _room.relief.on_ground(link.from, BEAM_HEIGHT)
		)
	for blast in report.blasts:
		var place := _room.relief.on_ground(blast.center, BEAM_HEIGHT)
		var color := BlastEffect.ELEMENT_COLORS[blast.element]
		if blast.is_critical:
			color = BeamEffect.CRITICAL_RIM
			_room.haze.burst(blast.center, blast.radius)
			_room.awakening.call_light(place).kindle()
		else:
			_room.haze.part(blast.center, blast.radius)
		_add_effect(BlastEffect.create(blast.radius, color), place)
	_show_hits(report, tier)


func _show_hits(report: StrikeReport, tier: int) -> void:
	_sounds.strike_spread(report)
	for id in report.caught_fire:
		_enemies[id].burn(Burn.SECONDS)
	for id in report.froze:
		_enemies[id].freeze(_session.fight.frozen_seconds_of(id))
	for hit in report.hits:
		_show_hit(hit, tier, report.is_finisher)
	if _boss:
		_follow_boss(report, tier)
	_open_doors_if_cleared()


func _follow_boss(report: StrikeReport, tier: int) -> void:
	if _session.did_win:
		_end_boss_fight(report, tier)
	else:
		_boss.enter_stage(_session.fight.boss.stages.current)


func _end_boss_fight(report: StrikeReport, tier: int) -> void:
	_player.set_active(false)
	get_tree().call_group(THREAT_GROUP, "queue_free")
	for enemy: Enemy in _enemies.values():
		if enemy != _boss:
			_show_remains(enemy, _away_from_player(enemy), BeamEffect.core_color(tier))
	_enemies.clear()
	for hit in report.hits:
		if hit.enemy_id == _boss.get_instance_id():
			_show_points(hit, _boss.global_position, tier)
	_boss_stage.fall(_boss)
	_boss = null


func _on_boss_gone(place: Vector3) -> void:
	_hold_still()
	_story.tell_ending(_session.chapter.id, place, func() -> void:
		_go_on()
		_show_result())


func _open_doors_if_cleared() -> void:
	if _are_doors_open or _session.state != RunSession.State.DOOR_OPEN:
		return
	_are_doors_open = true
	get_tree().call_group(THREAT_GROUP, "queue_free")
	_room.open_doors(_session.offers_hard_door)
	if _session.offers_chest:
		_room.offer_chest()
	_hud.announce("DOOR_OPEN")
	_celebrate_room()


func _celebrate_room() -> void:
	_time.slow(ROOM_END_SECONDS, ROOM_END_TIME_SCALE)
	_room.awakening.flood()
	_add_effect(LightFlood.create(_room.size), _player.global_position)


func _show_hit(hit: StrikeReport.Hit, tier: int, is_finisher: bool) -> void:
	var enemy := _enemies[hit.enemy_id]
	var place := enemy.global_position
	var away := _away_from_player(enemy)
	if hit.blocked:
		_shatter(place, -away, STEEL_COLOR, SPARKS)
		return
	# The flames on its body already show what fire does to it.
	if hit.source == StrikeReport.Source.BURN and not hit.died:
		return
	var sparks := SparkEffect.try_create(get_tree(), away, BeamEffect.rim_color(tier), is_finisher)
	if sparks:
		_add_effect(sparks, place + Vector3.UP * SHATTER_HEIGHT)
	if hit.broke_shield:
		enemy.lose_shield()
		_shatter(place, away, STEEL_COLOR)
	if hit.died and enemy != _boss:
		_show_points(hit, place, tier)
		_show_remains(enemy, away, _color_of_death(hit, tier))
		if hit.shattered:
			_shatter(place, away, SpellEffect.ICE, ICE_SHARDS)
		_enemies.erase(hit.enemy_id)
		return
	enemy.knock_back(away)
	if hit.slow_seconds > 0.0:
		enemy.slow(hit.slow_seconds)
	# A boss has a fall of its own.
	if hit.became_statue and enemy != _boss:
		enemy.freeze(Frost.STATUE_SECONDS)


func _color_of_death(hit: StrikeReport.Hit, tier: int) -> Color:
	if hit.shattered:
		return SpellEffect.ICE
	if hit.source == StrikeReport.Source.BURN:
		return SpecialEffect.GOLD
	return BeamEffect.core_color(tier)


func _away_from_player(enemy: Enemy) -> Vector2:
	return Ground.to_plane(enemy.global_position - _player.global_position).normalized()


func _show_points(hit: StrikeReport.Hit, place: Vector3, tier: int) -> void:
	_add_effect(
		FloatingScore.create(hit.points_awarded, hit.multiplier, BeamEffect.rim_color(tier)),
		place + Vector3.UP * SCORE_HEIGHT
	)


## The enemy is gone, its body falls apart in light.
func _show_remains(enemy: Enemy, away: Vector2, color: Color) -> void:
	var place := enemy.global_position
	_shatter(place, away, color)
	_add_effect(RemainsEffect.create(enemy.give_up_body(), away, color), place)
	enemy.queue_free()
	_room.awakening.follow(_session.room_progress)
	var candles := _room.awakening.call_light(place)
	var light := SoulLight.create(candles.global_position, candles.kindle)
	light.position = place + Vector3.UP * SHATTER_HEIGHT
	# Whoever leaves the room leaves the lights behind that still fly there.
	_room.add_child(light)


func _shatter(
	place: Vector3, direction: Vector2, color: Color, shards: int = ShatterEffect.SHARDS
) -> void:
	_add_effect(
		ShatterEffect.create(direction, color, shards), place + Vector3.UP * SHATTER_HEIGHT
	)


func _add_effect(effect: Node3D, place: Vector3) -> void:
	effect.position = place
	add_child(effect)
