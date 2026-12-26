class_name Run
extends Node3D
## Wires the run's rules to the scene: input goes in, reports come out as feedback.

const LAYOUTS: Dictionary[StringName, PackedScene] = {
	&"crypt": preload("res://game/rooms/crypt.tscn"),
	&"crypt_hall": preload("res://game/rooms/crypt_hall.tscn"),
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
	&"reading_hall": preload("res://game/rooms/reading_hall.tscn"),
	&"drowned_aisles": preload("res://game/rooms/drowned_aisles.tscn"),
	&"spiked_stacks": preload("res://game/rooms/spiked_stacks.tscn"),
	&"spiked_reading_room": preload("res://game/rooms/spiked_reading_room.tscn"),
	&"falling_shelves": preload("res://game/rooms/falling_shelves.tscn"),
	&"leaning_stacks": preload("res://game/rooms/leaning_stacks.tscn"),
	&"dark_archive": preload("res://game/rooms/dark_archive.tscn"),
	&"black_water": preload("res://game/rooms/black_water.tscn"),
	&"sage_hall": preload("res://game/rooms/sage_hall.tscn"),
	&"marble_court": preload("res://game/rooms/marble_court.tscn"),
	&"long_gallery": preload("res://game/rooms/long_gallery.tscn"),
	&"windy_passage": preload("res://game/rooms/windy_passage.tscn"),
	&"pennant_court": preload("res://game/rooms/pennant_court.tscn"),
	&"broken_bridge": preload("res://game/rooms/broken_bridge.tscn"),
	&"pendulum_yard": preload("res://game/rooms/pendulum_yard.tscn"),
	&"ring_terrace": preload("res://game/rooms/ring_terrace.tscn"),
	&"throne_stairs": preload("res://game/rooms/throne_stairs.tscn"),
	&"throne_terrace": preload("res://game/rooms/throne_terrace.tscn"),
}
const LOOKS: Dictionary[StringName, ChapterLook] = {
	ChapterCatalog.CRYPT: preload("res://content/chapters/crypt.tres"),
	ChapterCatalog.FADING_CATHEDRAL: preload("res://content/chapters/fading_cathedral.tres"),
	ChapterCatalog.FROZEN_RAMPARTS: preload("res://content/chapters/frozen_ramparts.tres"),
	ChapterCatalog.SUNKEN_LIBRARY: preload("res://content/chapters/sunken_library.tres"),
	ChapterCatalog.BROKEN_PALACE: preload("res://content/chapters/broken_palace.tres"),
}
const SWORDS: Array[SwordResource] = [
	preload("res://content/swords/safak.tres"),
	preload("res://content/swords/mizrak_isigi.tres"),
	preload("res://content/swords/gunes_cekici.tres"),
	preload("res://content/swords/ikiz_hancer.tres"),
	preload("res://content/swords/isik_kamcisi.tres"),
	preload("res://content/swords/antik_tabanca.tres"),
]
const HIT_FREEZE := 0.045
const CRITICAL_FREEZE := 0.1
const FINISHER_FREEZE := 0.08
const DEATH_FREEZE := 0.25
const HIT_SHAKE := 0.05
const FINISHER_SHAKE := 0.15
const HURT_SHAKE := 0.2
## Every shot kicks, whether it meets somebody or not. The last one of the drum as hard as a finisher.
const RECOIL_SHAKE := 0.04
const STONE_COLOR := Color(0.62, 0.6, 0.66)
const STONE_SPLINTERS := 12
const SHATTER_HEIGHT := 0.7
const BEAM_HEIGHT := 0.6
const REFLECTION_DELAY := 0.05
const REFLECTION_FLASH_RADIUS := 0.8
## Long enough to see the knight fall.
const DEFEAT_PAUSE_SECONDS := 1.5
const STEEL_COLOR := Color(0.8, 0.9, 1.0)
const IMAGE_COLOR := Color(0.45, 0.95, 0.8)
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
const GLASS_SHARDS := 24
## The knight rises again: how far the wave goes, and from how high his light comes.
const RETURN_RADIUS := 4.0
const RETURN_HEIGHT := 4.0
const DODGE_SECONDS := 0.5
const DODGE_TIME_SCALE := 0.3
const CANDLE_CLEARING := 2.0
const HINT_SECONDS := 6.0
## What somebody who cannot see hears.
const NOISE_RADIUS := 2.5
const NOISE_COLOR := Color(0.75, 0.95, 0.85)
const SNUFFERS := 3
const CANDELABRUM := preload("res://game/rooms/candelabrum.tscn")
const PULL_REACH := 8.0
const PULL_NEAREST := 2.0
## In game time, which runs slow during a special attack.
const PULL_SPEED := 60.0
## Where the player's own progress is kept.
const SAVE_PATH := "user://progress.json"
const DIARY_PATH := "user://diary.jsonl"
## What the player is hurt by when it is no enemy.
const TRAP := &"trap"

## Survives reloading the scene, so a new run starts with the same sword.
static var _sword: SwordResource
## Whoever only takes another sword has just seen the opening.
static var _is_changing_sword := false
## Chosen in the menu, and kept from run to run like the sword.
static var _chapter := ChapterCatalog.FADING_CATHEDRAL
static var _level := 1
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
## Null outside the prologue.
var _lessons: LessonStage
var _room: Room
var _enemies: Dictionary[int, Enemy] = {}
var _boss: Boss
var _are_doors_open := false
var _is_pulling := false
## Each is explained only once in a run.
var _explained: Array[String] = []
## The shadow of the knight has taken the light of the room for good.
var _is_light_gone := false
var _is_terrace_breaking := false
## Stands among the candles of the boss and is none. Null without one.
var _false_candle: VotiveCandles
var _special_effect: SpecialEffect
## A special that stands there for a while. Null unless there is one.
var _standing_light: Swing
var _struck_by_light: StruckOnce
## Where the last dash began.
var _dash_place: Vector3
var _struck_by_dash: Dictionary[int, bool] = {}
## Which of the sword's blows fell last. An echo is only its light once more.
var _blow := 0
## On their way through the room.
var _crescents: Array[LightCrescent] = []
## Light on its way into the weapon. It frees itself.
var _loading_glints: ReloadGlints
## Falls when the knight lands.
var _leap_strike: SecondStrike
## What goes on once a boon is chosen: the walk through the room, or the way out.
var _after_boon: Callable
## Who gives the boon of this room.
var _candle_maker: CandleMaker

@onready var _player: Player = $Player
@onready var _numbers := _add_numbers()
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
@onready var _boon_screen: BoonScreen = $BoonScreen
@onready var _end_screen: RunEndScreen = $RunEndScreen
@onready var _pause_screen: PauseScreen = $PauseScreen
@onready var _fade: Fade = $Fade
@onready var _sounds: RunSounds = $Sounds


func _ready() -> void:
	progress_store = _choose_store()
	run_diary = _choose_diary()
	_progress = progress_store.load_progress()
	_player.slash_requested.connect(_on_slash_requested)
	_player.throw_requested.connect(_on_throw_requested)
	_player.landed.connect(_on_player_landed)
	_player.special_requested.connect(_on_special_requested)
	_player.dash_started.connect(_on_dash_started)
	_player.dashed.connect(_on_player_dashed)
	_spawner.spawned.connect(_on_enemy_spawned)
	_sword_screen.chosen.connect(_on_sword_chosen)
	_sword_screen.look_chosen.connect(_on_look_chosen)
	_shop_screen.left.connect(_on_shop_left)
	_reward_screen.chosen.connect(_on_reward_chosen)
	_boon_screen.chosen.connect(_on_boon_chosen)
	_end_screen.retried.connect(_restart)
	_end_screen.sword_change_requested.connect(_change_sword)
	_end_screen.menu_requested.connect(_go_to_menu)
	_end_screen.candle_lit.connect(func() -> void: progress_store.save_progress(_progress))
	_sword_screen.cancelled.connect(_go_to_menu)
	_pause_screen.restart_requested.connect(_restart)
	_pause_screen.menu_requested.connect(_go_to_menu)
	_boss_stage.over.connect(_on_boss_gone)
	_boss_stage.burst.connect(_sounds.boss_burst)
	_boss_stage.crown_fell.connect(_sounds.crown_fell)
	_story.heard.connect(_sounds.scene_heard)
	_sounds.follow_screens(_sword_screen, _shop_screen, _reward_screen, _boon_screen)
	_story.prepare(_progress, progress_store)
	if not _choose_chapter().lessons.is_empty():
		_begin_prologue()
	elif _sword:
		_start_run()
	else:
		_hold_still()
		if _is_changing_sword:
			_wait_for_sword()
		else:
			_story.tell_opening(_choose_chapter().id, _wait_for_sword)
	_is_changing_sword = false


## Always with Dawn on the first level. Its scenes are told every time, and nobody writes anything down.
func _begin_prologue() -> void:
	run_diary = MemoryRunDiary.new()
	_level = 1
	_hud.is_teaching = true
	_pause_screen.offers_skip = true
	_pause_screen.skip_requested.connect(_leave_prologue)
	_story.prepare(Progress.new(), MemoryProgressStore.new())
	var begin := _on_sword_chosen.bind(SWORDS[0])
	if _sword:
		begin.call()
	else:
		_hold_still()
		_story.tell_opening(_chapter, begin)


## Played to its end or skipped, it is over for good. The first chapter begins with the choice of a sword.
func _leave_prologue() -> void:
	_progress.remember_seen(Story.PROLOGUE)
	progress_store.save_progress(_progress)
	_chapter = ChapterCatalog.FADING_CATHEDRAL
	_change_sword()


## Only the game itself, started as such, touches the player's own progress.
func _choose_store() -> ProgressStore:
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


func _on_look_chosen(look: StringName) -> void:
	_progress.wear(look)
	progress_store.save_progress(_progress)
	KnightLook.wear(_player, _progress.look)


func _on_sword_chosen(sword: SwordResource) -> void:
	_sword = sword
	_go_on()
	_start_run()


func _start_run() -> void:
	_session = RunSession.new(
		_sword.to_sword(), PhysicsWallProbe.new(get_world_3d()), EngineRandomSource.new(randi()),
		_progress.unlocked_items(), _choose_chapter(), Difficulty.at(_level), fortune,
		_progress.unlocked_boons(), _progress.strengths
	)
	_spawner.pace = _session.difficulty.speed_factor
	_session.power_worked.connect(_hud.show_power_at_work)
	_session.power_worked.connect(_on_power_worked)
	_session.dash_returned.connect(_on_dash_returned)
	_session.reload_started.connect(_on_reload_started)
	_session.reloaded.connect(_sounds.reloaded)
	_session.player_returned.connect(_on_player_returned)
	_pause_screen.show_place(_session.chapter, _session.difficulty)
	_special_stage.wear(LOOKS[_session.chapter.id])
	if _session.course == null:
		_count_goals()
	_chronicler = RunChronicler.new(_session, _sword.id, run_diary)
	KnightLook.wear(_player, _progress.look)
	_player.equip(_sword)
	_hud.show_weapon(_sword.id)
	_enter_room()
	if Rehearsal.is_due():
		await _rehearse()
	if _level > 1:
		_hud.announce(tr("LEVEL_NUMBER") % _level)


func _count_goals() -> void:
	_tracker = ProgressTracker.new(_session, _progress, progress_store)
	_tracker.goal_reached.connect(_on_goal_reached)
	_tracker.run_began()


func _rehearse() -> void:
	_hold_still()
	_fade.close("RUN_PREPARING")
	var rehearsal := Rehearsal.create(_player, SWORDS)
	add_child(rehearsal)
	rehearsal.play()
	await rehearsal.over
	_fade.open()
	_go_on()
	_player.set_active(true)


func _choose_chapter() -> Chapter:
	return ChapterCatalog.find(_chapter)


func _physics_process(delta: float) -> void:
	_spawner.spawn(_session.tick(delta))
	_chronicler.tick(delta)
	_burn_enemies(delta)
	_fly(delta)
	if _standing_light:
		_strike_who_steps_in()
	if _is_pulling:
		_pull_enemies(delta)


func _process(_delta: float) -> void:
	_hud.show_run(_session, BeamEffect.rim_color(_session.fight.tier))
	_hud.show_dash(_player.dash_ratio)
	if _session.shots > 0:
		_hud.show_shots(_session.shots, _session.shots_left, _session.is_reloading)
	_show_light()
	_show_truth()
	_show_swallowed_light()
	_player.is_charged = _session.is_counter_ready
	_sounds.watch(_session)


## The room lights up as it is won, and the knight's own light makes up for the dark.
func _show_light() -> void:
	var awakening := _room.awakening
	if not _is_light_gone:
		awakening.follow(_session.room_progress)
	awakening.hush = _special_stage.stage_light
	awakening.blaze = float(_session.fight.tier) / (BeamEffect.CORE_COLORS.size() - 1)
	_special_stage.room_light = awakening.light_share
	_player.lantern = 1.0 - minf(awakening.brightness, _special_stage.stage_light)


## Images turn hollow where a candle burns.
func _show_truth() -> void:
	for enemy: Enemy in _enemies.values():
		if enemy.is_image:
			(enemy as Mirage).is_seen_through = _room.is_in_candle_light(enemy.global_position)


func _show_swallowed_light() -> void:
	_room.show_candles()
	if _false_candle == null:
		return
	if _session.fight.boss.swallowed.trap == SwallowedLight.NOWHERE:
		_shatter(_false_candle.global_position, Vector2.ZERO, IMAGE_COLOR)
		_false_candle.queue_free()
		_false_candle = null
		return
	var is_revealed := _room.is_in_candle_light(_false_candle.global_position)
	for mesh: MeshInstance3D in _false_candle.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = CharacterModel.HOLLOW if is_revealed else null


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_pause()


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
		if _session:
			_pause_screen.show_powers(
				_session.inventory.items, _session.boons.boons)
		_pause_screen.open()


func _go_to_menu() -> void:
	_sword = null
	get_tree().change_scene_to_file(MainMenu.PATH)


func _restart() -> void:
	get_tree().reload_current_scene()


func _change_sword() -> void:
	_sword = null
	_is_changing_sword = true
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
	for crescent in _crescents:
		crescent.queue_free()
	_crescents.clear()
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
	elif _session.course:
		_begin_lessons()


func _begin_lessons() -> void:
	_lessons = LessonStage.new(_session.course, _room, _hud, _spawner)
	_sounds.follow_lessons(_session.course)
	var maker := _invite_candle_maker(TalkCatalog.introduction(), _room.maker_place())
	maker.spoke.connect(_lessons.make_room_for_talk)
	maker.told.connect(_session.course.tell.bind(Lesson.Deed.MEET))


func _meet_boss() -> void:
	_hud.hide_lesson()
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
	if _session.offers_boon:
		_offer_boon(_leave_room.bind(through_hard_door))
	else:
		_leave_room(through_hard_door)


func _leave_room(through_hard_door: bool) -> void:
	_fade.through(func() -> void:
		_session.enter_door(through_hard_door)
		_show_next_step())


func _on_candle_maker_told() -> void:
	if _session.offers_boon and not _boon_screen.visible:
		_offer_boon(_player.set_active.bind(true))


func _offer_boon(after: Callable) -> void:
	_after_boon = after
	_player.set_active(false)
	_candle_maker.hush()
	_boon_screen.open(_session.boon_options, _session.boons)


func _on_boon_chosen(index: int) -> void:
	var element := _session.boon_options[index].element
	_session.choose_boon(index)
	add_child(BoonEffect.blessing(_candle_maker.candle_place(), _player, element))
	_after_boon.call()


func _on_power_worked(id: StringName) -> void:
	if id == BoonCatalog.CROWN_LIGHT:
		add_child(BoonEffect.crown_light(_player))


func _on_dash_returned() -> void:
	_player.give_dash_back()
	add_child(BoonEffect.shadow_step(_player, _dash_place))


## The candle that burned for the first death has gone out, and its light raises the knight.
func _on_player_returned() -> void:
	_hud.show_return()
	_time.freeze(DEATH_FREEZE)
	_camera_shake.shake(FINISHER_SHAKE)
	_sounds.knight_returned()
	var place := _player.global_position
	add_child(BoonEffect.blessing(place + Vector3.UP * RETURN_HEIGHT, _player))
	_add_effect(BlastEffect.create(RETURN_RADIUS, SpecialEffect.GOLD), place + Vector3.UP * BEAM_HEIGHT)


func _on_shop_left(is_hard: bool) -> void:
	_fade.through(func() -> void:
		_session.leave_shop(is_hard)
		_show_next_step())


func _on_reward_chosen(index: int) -> void:
	_fade.through(func() -> void:
		_session.choose_reward(index)
		_show_next_step())


func _show_next_step() -> void:
	match _session.state:
		RunSession.State.FIGHTING:
			_enter_room()
		RunSession.State.SHOPPING:
			_shop_screen.open(_session.shop, _session.wallet, _session.offers_hard_door)
		RunSession.State.REWARD:
			_reward_screen.open(_session.reward)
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
	if not _room.broken_edges.is_empty():
		_explain("EDGE_IS_BROKEN")
	enemy.crashed.connect(_on_enemy_crashed.bind(id))
	enemy.went_over.connect(_on_enemy_went_over.bind(id))
	enemy.threat_released.connect(_on_threat_released.bind(kind))
	if enemy is Bomber:
		(enemy as Bomber).exploded.connect(_on_bomber_exploded.bind(enemy))
	elif enemy is BellRinger:
		(enemy as BellRinger).bell_rung.connect(_on_bell_rung.bind(enemy))
	elif enemy is Mirage:
		(enemy as Mirage).split.connect(_on_split.bind(id))
	elif enemy is Scribe:
		var scribe := enemy as Scribe
		scribe.show_sign(_sword.model)
		scribe.blow_struck.connect(_on_blow_struck)
	elif enemy is BlindLibrarian:
		(enemy as BlindLibrarian).prey_crushed.connect(_hurt_player.bind(kind, true))
		(enemy as BlindLibrarian).ground_struck.connect(_on_ground_struck.bind(id))
	elif enemy is Snuffer:
		(enemy as Snuffer).stands = _room.candelabra()
		(enemy as Snuffer).candle_snuffed.connect(_room.snuff_candle)
	elif enemy is Boss:
		_boss = enemy
		_boss.prey_crushed.connect(_hurt_player.bind(kind, true))
		_boss.guards_called.connect(func() -> void: _spawner.spawn(_session.call_guards()))
		if _boss is ShadowSage:
			_follow_sage(_boss as ShadowSage, id)
		elif _boss is CrownedKing:
			_follow_king(_boss as CrownedKing)
		_boss_stage.enter(_boss, kind)
		if _story.is_telling:
			_boss.stay(INF)
		_story.boss_arrived(_boss, kind)


func _on_split(places: Array[Vector3], id: int) -> void:
	var images := _session.split(id)
	for i in images.size():
		_spawner.spawn_at(images[i], places[i])
	_explain("CANDLES_SHOW_IMAGES")


func _explain(hint: String) -> void:
	if hint not in _explained:
		_explained.append(hint)
		_hud.announce(hint, HINT_SECONDS)


func _follow_sage(sage: ShadowSage, id: int) -> void:
	sage.split.connect(_on_split.bind(id))
	sage.blow_struck.connect(_on_blow_struck)
	sage.light_drawn.connect(_on_light_drawn.bind(sage))
	sage.light_burst.connect(_on_light_burst.bind(sage))
	sage.snuffers_called.connect(func() -> void:
		var snuffers: Array[StringName] = []
		snuffers.resize(SNUFFERS)
		snuffers.fill(EnemyCatalog.SNUFFER)
		_spawner.spawn(snuffers))
	sage.false_candle_set.connect(_set_false_candle.bind(sage))
	sage.shape_taken.connect(_on_shape_taken.bind(sage))


func _follow_king(king: CrownedKing) -> void:
	king.left_open.connect(_session.open_boss)
	king.terrace_struck.connect(_break_terrace)
	king.light_pulled.connect(_on_light_pulled.bind(king))
	king.light_flowed_back.connect(_on_light_flowed_back)


## One strip after the other, and never two at once.
func _break_terrace() -> void:
	var ledges := _room.loose_ledges()
	if ledges.is_empty() or _is_terrace_breaking:
		return
	_is_terrace_breaking = true
	ledges[0].broke_away.connect(func() -> void: _is_terrace_breaking = false)
	_sounds.ledge_loosened(ledges[0])
	ledges[0].break_off()


func _on_light_pulled(king: CrownedKing) -> void:
	_explain("LIGHT_IS_PULLED")
	var goal := king.global_position + Vector3.UP * BossFall.HEART_HEIGHT
	var light := SoulLight.create(goal, func() -> void: pass)
	light.position = _player.global_position + Vector3.UP * SHATTER_HEIGHT
	_room.add_child(light)


## The helmet cannot hold it any longer.
func _on_light_flowed_back() -> void:
	_session.light_flows_back()
	_player.is_overflowing = true
	_camera_shake.shake(FINISHER_SHAKE)
	_add_effect(
		BlastEffect.create(PULL_REACH, SpecialEffect.GOLD), _player.global_position + Vector3.UP * BEAM_HEIGHT)
	_add_effect(LightFlood.create(_room.size), _player.global_position)


func _on_light_drawn(sage: ShadowSage) -> void:
	_session.swallow_light(_room.dark_candles)
	sage.light = _session.fight.boss.swallowed
	_hud.announce("LIGHT_SWALLOWED", HINT_SECONDS)
	for stand in _room.candelabra():
		var flame := SoulLight.create(sage.global_position + Vector3.UP * BossFall.HEART_HEIGHT, func() -> void: pass)
		flame.position = stand.global_position + Vector3.UP * SHATTER_HEIGHT
		_room.add_child(flame)


func _on_light_burst(sage: ShadowSage) -> void:
	_hud.announce("LIGHT_TAKEN_BACK")
	_camera_shake.shake(FINISHER_SHAKE)
	_add_effect(
		BlastEffect.create(PULL_REACH, SpecialEffect.GOLD), sage.global_position + Vector3.UP * BEAM_HEIGHT)
	_add_effect(LightFlood.create(_room.size), sage.global_position)


func _set_false_candle(sage: ShadowSage) -> void:
	_false_candle = CANDELABRUM.instantiate()
	_false_candle.position = _room.place_between_candles()
	add_child(_false_candle)
	_false_candle.snuff()
	sage.light.trap = Ground.to_plane(_false_candle.global_position)


func _on_shape_taken(sage: ShadowSage) -> void:
	_is_light_gone = true
	_room.dark_candles.go_all_out()
	_room.awakening.fall_dark()
	sage.take_shape(_sword)


func _on_blow_struck(placed: PlacedBeam) -> void:
	_add_effect(BeamEffect.create(placed, 0, 1.0).as_hostile(), _room.relief.on_ground(placed.origin))


## Its blow spares nobody but itself.
func _on_ground_struck(center: Vector2, radius: float, id: int) -> void:
	_boss_stage.show_impact(_room.relief.on_ground(center), radius)
	var victims := _find_enemies_within(center, radius)
	victims.erase(id)
	_show_hits(_session.librarian_struck(victims), _session.fight.tier)


func _make_noise() -> void:
	var place := Ground.to_plane(_player.global_position)
	var listeners := _enemies.values().filter(func(enemy: Enemy) -> bool: return enemy is BlindLibrarian)
	if listeners.is_empty():
		return
	for librarian: BlindLibrarian in listeners:
		librarian.hear(place)
	_add_effect(BlastEffect.create(NOISE_RADIUS, NOISE_COLOR), _room.relief.on_ground(place, BEAM_HEIGHT))
	_explain("LIBRARIAN_HEARS")


func _teach_scribes() -> void:
	for id in _enemies:
		if _enemies[id] is Scribe:
			(_enemies[id] as Scribe).learn(_session.fight.blows_written_by(id))
			_explain("SCRIBE_WRITES")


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
		BlastEffect.create(BellRinger.WAVE_RADIUS, SpecialEffect.ICE),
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
	var enemies := _enemies_around()
	var swing := _session.fight.try_swing(Ground.to_plane(_player.global_position), _player.aim_blow(enemies))
	if swing == null:
		return
	_player.clear_slash_request()
	var is_leap := swing.is_finisher or swing.kind == Swing.Kind.DASH
	_player.lunge(swing.main.direction, Player.LEAP_AHEAD if is_leap else Player.STEP_AHEAD, enemies)
	_teach_scribes()
	_release(swing, tier)
	var echo := _session.echo_of(swing)
	if echo:
		create_tween().tween_callback(_release_echo.bind(echo, tier)).set_delay(ECHO_DELAY)


## Where they stand as seen from the knight.
func _enemies_around() -> Array[Vector2]:
	var origin := Ground.to_plane(_player.global_position)
	var places: Array[Vector2] = []
	for target in _targets():
		places.append(target.position - origin)
	return places


## Whoever presses anew while the weapon is stuck somewhere calls it back.
func _on_throw_requested(is_fresh := true) -> void:
	if _player.is_protected or (is_fresh and _recall_weapon()):
		return
	var move := _session.second_move
	if move == null:
		return
	var enemies := _enemies_around()
	var origin := Ground.to_plane(_player.global_position)
	var direction := _player.aim_blow(enemies, maxf(move.reach, _sword.reach))
	var strike := _session.try_second_move(origin, direction)
	if strike == null:
		return
	_sounds.thrown(_sword.id)
	if strike.kind == SecondMove.Kind.LEAP:
		_leap_strike = strike
		_player.leap(direction, _player.aimed_distance(enemies, move.reach))
		return
	_player.play_throw(direction, move.reach)
	for flight in strike.flights:
		_launch(flight)
	if strike.swing:
		_release_at_once(strike.swing)


func _recall_weapon() -> bool:
	for crescent in _crescents:
		if crescent.flight.is_stuck:
			crescent.flight.recall()
			_player.play_recall()
			_sounds.recalled()
			return true
	return false


func _launch(flight: FlyingBeam) -> void:
	var weapon := null if flight.move.kind == SecondMove.Kind.THROW else _sword.model
	var crescent := LightCrescent.create(flight, _room.relief, _session.fight.tier, weapon)
	var boon := _session.boons.on(Boon.Move.THROW)
	if boon:
		crescent.add_child(BoonEffect.flight(boon.element, flight.move.width))
	add_child(crescent)
	_crescents.append(crescent)


func _on_player_landed() -> void:
	if _session.state != RunSession.State.FIGHTING:
		return
	_player.play_landing()
	_sounds.landed(_sword.id)
	_camera_shake.shake(FINISHER_SHAKE)
	_release_at_once(_leap_strike.landing(Ground.to_plane(_player.global_position)))


func _on_reload_started(seconds: float) -> void:
	_player.play_reload(seconds)
	_sounds.reload_started()
	_show_loading(seconds)


func _show_loading(seconds: float) -> void:
	if is_instance_valid(_loading_glints):
		_loading_glints.queue_free()
	_loading_glints = ReloadGlints.create(_player, seconds, _session.fight.tier)
	add_child(_loading_glints)


## A second move that needs no time to arrive.
func _release_at_once(released: Swing) -> void:
	var swing := _session.fight.let_fly(released, _targets())
	var tier := _session.fight.tier
	for placed in swing.beams:
		_room.haze.follow_blow(placed)
	if _sword.shoots:
		_show_bullets(swing, tier)
	else:
		_answer_from_the_ground(swing, tier)
		_add_effect(BeamEffect.create(swing.main, tier, 1.0), _room.relief.on_ground(swing.main.origin))
	_show_element(swing)
	_light_candles(swing)
	if swing.is_loud:
		_make_noise()
	_show_report(_session.strike(swing, _targets()), tier)


func _on_enemy_crashed(id: int) -> void:
	if not _enemies.has(id):
		return
	_sounds.crashed()
	_show_hits(_session.crash_struck(id), _session.fight.tier)


func _on_enemy_went_over(outward: Vector2, id: int) -> void:
	if not _enemies.has(id):
		return
	var ram := _enemies[id] as RamBearer
	var report := _session.ran_over(id) if ram and ram.has_run_over else _session.fell(id)
	for clinging in report.clung:
		_enemies[clinging].cling(outward, ArenaSession.CLINGING_SECONDS)
	_show_hits(report, _session.fight.tier)


func _fly(delta: float) -> void:
	var hand := Ground.to_plane(_player.global_position)
	for crescent: LightCrescent in _crescents.duplicate():
		var flight := crescent.flight
		if _session.state == RunSession.State.FIGHTING:
			var swing := flight.advance(delta, hand)
			crescent.follow()
			if swing:
				_strike_on_the_way(flight, swing)
		if flight.is_over or _session.state != RunSession.State.FIGHTING:
			_crescents.erase(crescent)
			crescent.burn_out()


func _strike_on_the_way(flight: FlyingBeam, swing: Swing) -> void:
	_light_candles(swing)
	var report := _session.strike(swing, flight.unstruck(_targets()))
	flight.remember(report)
	if not report.hits.is_empty():
		_show_crescent_strike(report)


## It cuts through a whole row, so time does not stop for each of them.
func _show_crescent_strike(report: StrikeReport) -> void:
	_camera_shake.shake(HIT_SHAKE)
	_sounds.slash_landed(report, _session.fight.tier)
	_show_strike(report, _session.fight.tier)


## The fight may have ended since the finisher.
func _release_echo(echo: Swing, tier: int) -> void:
	if _session.state == RunSession.State.FIGHTING:
		_release(echo, tier)


func _release(released: Swing, tier: int) -> void:
	var swing := _session.fight.let_fly(released, _targets())
	_show_swing(swing, tier)
	_light_candles(swing)
	if swing.is_loud:
		_make_noise()
	_show_report(_session.strike(swing, _targets()), tier)


func _light_candles(swing: Swing) -> void:
	var lit := _room.light_candles(swing)
	if lit.is_empty():
		return
	_sounds.candles_lit()
	for stand in lit:
		_room.haze.part(Ground.to_plane(stand.global_position), CANDLE_CLEARING)


func _on_special_requested() -> void:
	if _session.state != RunSession.State.FIGHTING or not _session.is_special_ready:
		return
	if _player.is_protected:
		return
	_player.is_protected = true
	_is_pulling = _session.pulls_before_special
	var stands := _sword.special_seconds > 0.0
	var seconds := SPECIAL_WINDUP_SECONDS + _sword.special_seconds if stands else SPECIAL_SECONDS
	_time.slow(SPECIAL_WINDUP_SECONDS if stands else SPECIAL_SECONDS, SPECIAL_TIME_SCALE)
	_player.play_gather()
	_special_stage.dim()
	_sounds.special_started(_is_pulling)
	_special_effect = SpecialEffect.create(_sword.id, _sword.to_sword().special, _player)
	add_child(_special_effect)
	_hud.announce_special("SWORD_%s_SPECIAL" % String(_sword.id).to_upper())
	var tween := create_tween().set_ignore_time_scale(true)
	tween.tween_callback(_release_special).set_delay(SPECIAL_WINDUP_SECONDS)
	tween.tween_callback(_end_special).set_delay(seconds - SPECIAL_WINDUP_SECONDS)


func _release_special() -> void:
	_is_pulling = false
	var origin := Ground.to_plane(_player.global_position)
	var swing := _session.try_special(origin, _player.aim)
	var tier := BeamEffect.CORE_COLORS.size() - 1
	_player.play_special()
	if _sword.special_seconds > 0.0:
		_player.is_held_still = true
		_standing_light = swing
		_struck_by_light = StruckOnce.new()
	else:
		_add_effect(
			BeamEffect.create(swing.main, tier, 1.0).as_special(), _room.relief.on_ground(origin))
	_special_effect.release(swing.main)
	_show_element(swing)
	_light_candles(swing)
	_make_noise()
	_room.haze.follow_blow(swing.main)
	_sounds.special_released(_sword.id)
	_time.freeze(SPECIAL_FREEZE)
	_camera_shake.shake(SPECIAL_SHAKE)
	var report := _session.strike(swing, _targets())
	if _standing_light:
		_struck_by_light.remember(report)
	_show_strike(report, tier)


## The great beam strikes everybody once, no matter when they get into it.
func _strike_who_steps_in() -> void:
	var newcomers := _struck_by_light.unstruck(_targets()).filter(
		func(target: ArenaSession.Target) -> bool:
			return not _standing_light.beams_covering(target.position, target.radius).is_empty())
	if newcomers.is_empty() or _session.state != RunSession.State.FIGHTING:
		return
	var report := _session.strike(_standing_light, newcomers)
	_struck_by_light.remember(report)
	_show_crescent_strike(report)


func _end_special() -> void:
	_player.is_protected = false
	_player.is_held_still = false
	_standing_light = null
	_special_stage.restore()
	_sounds.special_ended()


func _burn_enemies(delta: float) -> void:
	var report := _session.burn(delta, _targets())
	if not (report.hits.is_empty() and report.caught_fire.is_empty()):
		_show_strike(report, _session.fight.tier)


func _pull_enemies(delta: float) -> void:
	var center := Ground.to_plane(_player.global_position)
	for id in _find_enemies_within(center, PULL_REACH):
		_enemies[id].pull_towards(center, PULL_NEAREST, PULL_SPEED * delta)


func _on_dash_started(direction: Vector2) -> void:
	_dash_place = _player.global_position
	_struck_by_dash.clear()
	_session.dash_began()
	_sounds.dash()
	_make_noise()
	add_child(DashEffect.create(_player, direction))
	if not _player.is_protected and _is_harm_close():
		_reward_dodge()


func _is_harm_close() -> bool:
	var dangers: Array = _enemies.values() + get_tree().get_nodes_in_group(THREAT_GROUP)
	return dangers.any(func(danger: Node3D) -> bool:
		return danger.is_about_to_strike(CounterBlow.LAST_MOMENT_SECONDS))


func _reward_dodge() -> void:
	if _session.is_reloading:
		_show_loading(0.0)
	var report := _session.dodge_perfectly(Ground.to_plane(_player.global_position), _targets())
	if not report.slowed.is_empty():
		_add_effect(BoonEffect.still_snow(), _player.global_position)
	_show_hits(report, _session.fight.tier)
	_time.slow(DODGE_SECONDS, DODGE_TIME_SCALE)
	add_child(ScreenRipple.create(_player.global_position))
	_hud.announce("PERFECT_DODGE")
	_sounds.perfect_dodge()


func _on_player_dashed(from: Vector2, to: Vector2) -> void:
	if not _session.does_dash_strike or from.is_equal_approx(to):
		return
	var boon := _session.boons.on(Boon.Move.DASH)
	if boon:
		_add_effect(BoonEffect.path(boon.element, from, to), _room.relief.on_ground((from + to) / 2.0))
	if _session.has_light_trail:
		_add_effect(TrailEffect.create(to - from), _room.relief.on_ground((from + to) / 2.0, 0.04))
	var ids: Array[int] = []
	for id in _find_enemies_within(to, TRAIL_REACH):
		if not _struck_by_dash.has(id):
			_struck_by_dash[id] = true
			ids.append(id)
	_show_strike(_session.path_struck(ids, _targets()), _session.fight.tier)


func _targets() -> Array[ArenaSession.Target]:
	var targets: Array[ArenaSession.Target] = []
	for id in _enemies:
		var enemy := _enemies[id]
		var place := Ground.to_plane(enemy.global_position)
		targets.append(ArenaSession.Target.new(id, place, enemy.body_radius, enemy.facing))
	return targets


func _show_swing(swing: Swing, tier: int) -> void:
	match swing.kind:
		Swing.Kind.SLASH:
			_blow = _player.play_swing(
				_session.fight.swing_step, swing.main.beam.reach, swing.main.direction)
		Swing.Kind.DASH:
			_player.play_dash_blow(swing.main.beam.reach, swing.main.direction)
	var is_from_dash := swing.kind == Swing.Kind.DASH
	var sweep_sign := Player.DASH_SWEEP if is_from_dash else _sword.sweeps[_blow]
	var slope := 0.0 if is_from_dash else _sword.slopes[_blow]
	_sounds.swing(_sword.id, swing)
	_show_element(swing)
	for placed in swing.beams:
		_room.haze.follow_blow(placed)
	if _sword.shoots:
		_show_bullets(swing, tier)
		return
	_answer_from_the_ground(swing, tier)
	for placed in swing.beams:
		var is_reflected := placed.origin != swing.main.origin
		var delay := REFLECTION_DELAY if is_reflected else 0.0
		var place := _room.relief.on_ground(placed.origin)
		var effect := BeamEffect.create(placed, tier, sweep_sign, delay).sloping(slope)
		_add_effect(effect.as_critical() if swing.is_critical else effect, place)
		if is_reflected:
			_add_effect(
				BlastEffect.create(REFLECTION_FLASH_RADIUS, BeamEffect.rim_color(tier)),
				place + Vector3.UP * BEAM_HEIGHT
			)


## What strikes all around comes down on the ground. A moment later it cracks, glows and throws up stone.
func _answer_from_the_ground(swing: Swing, tier: int) -> void:
	var burst := swing.main.beam as BurstBeam
	if burst == null:
		return
	var place := _room.relief.on_ground(swing.main.origin)
	var answer := func() -> void:
		_add_effect(GroundScar.create(burst, BeamEffect.rim_color(tier)), place + Vector3.UP * GroundScar.HEIGHT)
		_shatter(place, Vector2.ZERO, STONE_COLOR, STONE_SPLINTERS)
		_camera_shake.shake(HIT_SHAKE * _sword.weight)
	create_tween().tween_callback(answer).set_delay(BeamEffect.SWEEP_SECONDS)


## All that leave the barrel share one flash. One that comes back from a wall has none.
func _show_bullets(swing: Swing, tier: int) -> void:
	var from_barrel := swing.beams.filter(
		func(placed: PlacedBeam) -> bool: return placed.origin == swing.main.origin)
	_show_shot(PistolShot.fan(from_barrel, tier), swing, swing.main.origin)
	_camera_shake.shake(FINISHER_SHAKE if swing.main.beam.is_finisher else RECOIL_SHAKE)
	for placed in swing.beams:
		if placed.origin != swing.main.origin:
			_show_shot(PistolShot.create(placed, tier, false), swing, placed.origin)


func _show_shot(shot: PistolShot, swing: Swing, origin: Vector2) -> void:
	_add_effect(shot.as_critical() if swing.is_critical else shot, _room.relief.on_ground(origin))


## The blade burns, freezes or crackles when a boon sits on its move.
func _show_element(swing: Swing) -> void:
	var boon := _session.boons.behind(swing)
	if boon:
		add_child(BoonEffect.swing(boon.element, swing, _room.relief, REFLECTION_DELAY))


func _show_report(report: StrikeReport, tier: int) -> void:
	if report.hits.is_empty():
		return
	var is_mighty := report.is_finisher or report.is_critical
	var freeze := (FINISHER_FREEZE if report.is_finisher else HIT_FREEZE) * _sword.weight
	_time.freeze(maxf(freeze, CRITICAL_FREEZE) if report.is_critical else freeze)
	_camera_shake.shake((FINISHER_SHAKE if is_mighty else HIT_SHAKE) * _sword.weight)
	_sounds.slash_landed(report, tier)
	_show_strike(report, tier)


func _show_strike(report: StrikeReport, tier: int) -> void:
	for link in report.sparks:
		_add_effect(BoonEffect.leap(link.to - link.from), _room.relief.on_ground(link.from))
		_show_touch(Boon.Element.SPARK, _room.relief.on_ground(link.to))
	for link in report.chain_links:
		_add_effect(
			LightningEffect.create(link.to - link.from), _room.relief.on_ground(link.from, BEAM_HEIGHT)
		)
	for blast in report.blasts:
		var place := _room.relief.on_ground(blast.center, BEAM_HEIGHT)
		if blast.is_from_boon:
			_add_effect(BoonEffect.ember_heart(blast.radius), _room.relief.on_ground(blast.center))
			continue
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
		_show_touch(Boon.Element.FIRE, _enemies[id].global_position, _enemies[id].body_radius)
	for id in report.froze:
		_enemies[id].freeze(_session.fight.frozen_seconds_of(id))
		_show_touch(Boon.Element.ICE, _enemies[id].global_position, _enemies[id].body_radius)
	for id in report.slowed:
		_enemies[id].slow(_session.fight.slow_seconds_of(id))
		_show_touch(Boon.Element.ICE, _enemies[id].global_position, _enemies[id].body_radius)
	for hit in report.hits:
		_show_hit(hit, tier, report)
	for id in report.vanished:
		_dispel(_enemies[id])
	for id in report.exposed:
		_shatter(_enemies[id].global_position, _away_from_player(_enemies[id]), IMAGE_COLOR, GLASS_SHARDS)
		_enemies[id].stagger()
	for id in report.awakened:
		_shatter(_enemies[id].global_position, Vector2.ZERO, IMAGE_COLOR)
		(_enemies[id] as Mirage).awaken()
	if report.awakened:
		_hud.announce("IMAGES_AWAKE")
	if _boss:
		_follow_boss(report, tier)
	_open_doors_if_cleared()


func _show_touch(
	element: Boon.Element, place: Vector3, body_radius := ElementTouch.USUAL_RADIUS
) -> void:
	_add_effect(BoonEffect.touch(element, _session.boons.is_paired(element), body_radius), place)


func _follow_boss(report: StrikeReport, tier: int) -> void:
	if _session.did_win:
		_end_boss_fight(report, tier)
	else:
		_boss.enter_stage(_session.fight.boss.stages.current)
		if _boss is CrownedKing:
			_shield_king(_boss as CrownedKing)


func _shield_king(king: CrownedKing) -> void:
	king.light_shield = _session.fight.boss.light_shield
	if king.light_shield:
		_explain("GUARDS_BREAK_SHIELD")


func _end_boss_fight(report: StrikeReport, tier: int) -> void:
	_player.set_active(false)
	_is_light_gone = false
	if _false_candle:
		_false_candle.queue_free()
		_false_candle = null
	_room.dark_candles.light_all()
	get_tree().call_group(THREAT_GROUP, "queue_free")
	for enemy: Enemy in _enemies.values():
		if enemy != _boss:
			_show_remains(enemy, _away_from_player(enemy), BeamEffect.core_color(tier))
	_enemies.clear()
	for hit in report.hits:
		if hit.enemy_id == _boss.get_instance_id():
			_numbers.show_points(hit, _boss.global_position, _away_from_player(_boss), _is_critical(hit, report))
	_boss_stage.fall(_boss, _room.broken_edges.nearest_way_out(Ground.to_plane(_boss.global_position)))
	_boss = null


func _on_boss_gone(place: Vector3) -> void:
	_hold_still()
	_story.tell_ending(_session.chapter, _room, place, func() -> void:
		if _session.course:
			_fade.through(_leave_prologue)
			return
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
	# In the prologue he has been there from the start.
	if _session.course == null and CandleMakerVisits.waits_in(_session.room_number):
		_welcome_candle_maker()


func _welcome_candle_maker() -> void:
	var talk := CandleMakerVisits.next_talk(
		_session.chapter.id, _session.room_number, _progress, EngineRandomSource.new(randi()))
	_candle_maker = _invite_candle_maker(talk, _room.guest_place())
	_candle_maker.told.connect(_on_candle_maker_told)


func _invite_candle_maker(talk: Talk, place: Vector3) -> CandleMaker:
	var maker := CandleMaker.create(talk, _player)
	maker.told.connect(func() -> void:
		if talk.is_story:
			_progress.remember_seen(talk.id)
			progress_store.save_progress(_progress))
	_room.add_child(maker)
	maker.global_position = place
	return maker


func _celebrate_room() -> void:
	_time.slow(ROOM_END_SECONDS, ROOM_END_TIME_SCALE)
	_room.celebrate()
	_add_effect(LightFlood.create(_room.size), _player.global_position)


func _show_hit(hit: StrikeReport.Hit, tier: int, report: StrikeReport) -> void:
	var enemy := _enemies[hit.enemy_id]
	var place := enemy.global_position
	var away := _away_from_player(enemy)
	if hit.blocked:
		_shatter(place, -away, STEEL_COLOR, SPARKS)
		return
	if hit.was_image:
		_shatter(place, away, IMAGE_COLOR, SPARKS)
		return
	if not (hit.died and enemy == _boss):
		_numbers.show_hit(hit, place, away, tier, _is_critical(hit, report))
	# The flames on its body already show what fire does to it.
	if hit.source == StrikeReport.Source.BURN and not hit.died:
		return
	var sparks := SparkEffect.try_create(get_tree(), away, BeamEffect.rim_color(tier), report.is_finisher)
	if sparks:
		_add_effect(sparks, place + Vector3.UP * SHATTER_HEIGHT)
	if hit.broke_shield:
		enemy.lose_shield()
		_shatter(place, away, STEEL_COLOR)
	var way_over := enemy.edge if hit.fell else _way_over(hit, enemy, away, report)
	if _boss and enemy != _boss and hit.source == StrikeReport.Source.BEAM:
		_session.hurl_guard(Ground.to_plane(place), away, Ground.to_plane(_boss.global_position))
	if hit.died and way_over != Vector2.ZERO and enemy != _boss:
		var distance := _room.broken_edges.distance_from(Ground.to_plane(place), way_over)
		_add_effect(FallEffect.create(enemy.give_up_body(), way_over, distance), place)
		_free_light_of(enemy, place)
		_enemies.erase(hit.enemy_id)
		return
	if hit.died and enemy != _boss:
		_show_remains(enemy, away, _color_of_death(hit, tier))
		if hit.shattered:
			_shatter(place, away, SpecialEffect.ICE, ICE_SHARDS)
		_enemies.erase(hit.enemy_id)
		return
	if hit.source == StrikeReport.Source.BEAM:
		enemy.knock_back(away, _sword.push, _sword.weight)
	else:
		enemy.knock_back(away)
	if hit.source == StrikeReport.Source.BEAM:
		if way_over != Vector2.ZERO:
			enemy.throw_back(way_over)
		elif report.throws_back:
			enemy.throw_back(away)
		elif report.pulls:
			enemy.reel_in(Ground.to_plane(_player.global_position))
	if hit.slow_seconds > 0.0:
		enemy.slow(hit.slow_seconds)
	# A boss has a fall of its own.
	if hit.became_statue and enemy != _boss:
		enemy.freeze(Frost.STATUE_SECONDS)


## Zero unless this blow sends the enemy through a gap in the balustrade.
func _way_over(
	hit: StrikeReport.Hit, enemy: Enemy, away: Vector2, report: StrikeReport
) -> Vector2:
	if hit.source != StrikeReport.Source.BEAM or report.pulls:
		return Vector2.ZERO
	return _room.broken_edges.way_over(Ground.to_plane(enemy.global_position), away, report.throws_back)


## An image was never there: no number, no gold, no light that flies away.
func _dispel(enemy: Enemy) -> void:
	_enemies.erase(enemy.get_instance_id())
	_add_effect(RemainsEffect.create(enemy.give_up_body(), Vector2.ZERO, IMAGE_COLOR), enemy.global_position)
	enemy.queue_free()


func _color_of_death(hit: StrikeReport.Hit, tier: int) -> Color:
	if hit.shattered:
		return SpecialEffect.ICE
	if hit.source == StrikeReport.Source.BURN:
		return SpecialEffect.GOLD
	return BeamEffect.core_color(tier)


func _away_from_player(enemy: Enemy) -> Vector2:
	return Ground.to_plane(enemy.global_position - _player.global_position).normalized()


## The blast and the chain that follow a critical blow are not critical themselves.
func _is_critical(hit: StrikeReport.Hit, report: StrikeReport) -> bool:
	return report.is_critical and hit.source == StrikeReport.Source.BEAM


## The enemy is gone, its body falls apart in light.
func _show_remains(enemy: Enemy, away: Vector2, color: Color) -> void:
	var place := enemy.global_position
	_shatter(place, away, color)
	_add_effect(RemainsEffect.create(enemy.give_up_body(), away, color), place)
	_free_light_of(enemy, place)


func _free_light_of(enemy: Enemy, place: Vector3) -> void:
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


func _add_numbers() -> HitNumbers:
	var numbers := HitNumbers.new()
	add_child(numbers)
	return numbers


func _add_effect(effect: Node3D, place: Vector3) -> void:
	effect.position = place
	add_child(effect)
