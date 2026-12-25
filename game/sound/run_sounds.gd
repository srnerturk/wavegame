class_name RunSounds
extends Node
## Gives the events of a run their sounds. Nothing in the game depends on what is heard.

## The ember mage is missing: the embers it lights give the warning. The bell speaks for its ringer.
const WINDUPS: Dictionary[StringName, StringName] = {
	EnemyCatalog.RUNNER: &"runner_windup",
	EnemyCatalog.FROSTLING: &"runner_windup",
	EnemyCatalog.EMBERLING: &"runner_windup",
	EnemyCatalog.SWARMLING: &"swarm_windup",
	EnemyCatalog.FROZEN_SOLDIER: &"runner_windup",
	EnemyCatalog.HOLLOW_ARMOUR: &"hollow_windup",
	EnemyCatalog.STONE_WHELP: &"whelp_windup",
	EnemyCatalog.RAM_BEARER: &"golem_charge",
	EnemyCatalog.CHAIN_WARDEN: &"anchor_swing",
	EnemyCatalog.SNOW_WOLF: &"wolf_growl",
	EnemyCatalog.SHIELDBEARER: &"shieldbearer_windup",
	EnemyCatalog.ARCHER: &"archer_aim",
	EnemyCatalog.RAMPART_ARCHER: &"rampart_aim",
	EnemyCatalog.BOMBER: &"bomber_fuse",
	EnemyCatalog.MIRAGE: &"runner_windup",
	EnemyCatalog.DAWNLESS_COMMANDER: &"commander_windup",
	EnemyCatalog.PAGE_CREATURE: &"page_windup",
	EnemyCatalog.SCRIBE: &"scribe_windup",
	EnemyCatalog.BLIND_LIBRARIAN: &"librarian_windup",
	EnemyCatalog.MIMIC: &"mimic_windup",
	# Whoever listens must not be able to tell them apart.
	EnemyCatalog.SAGE_IMAGE: &"sage_windup",
	EnemyCatalog.SHADOW_SAGE: &"sage_windup",
}
## For those whose own ice breaks, and not the player's.
const ICE_BREAKS: Dictionary[StringName, StringName] = {
	EnemyCatalog.FROZEN_SOLDIER: &"soldier_rise", EnemyCatalog.DAWNLESS_COMMANDER: &"commander_rise"
}
const BOSS_WINDUPS: Dictionary[StringName, StringName] = {
	FistAttack.BLOW: &"golem_windup", FireLanesAttack.BLOW: &"golem_windup",
	ChargeAttack.BLOW: &"golem_charge",
	ThroneCharge.BLOW: &"throne_windup", &"throne_claw": &"throne_windup",
	&"king_cut": &"king_windup", SlamAttack.BLOW: &"king_windup",
	&"shovel_slam": &"golem_windup", &"shovel_sweep": &"king_windup",
	DrainAttack.DRAIN: LIGHT_SWALLOWED,
}
const BOSS_BLOWS: Dictionary[StringName, StringName] = {
	DuelAttack.BLOW: &"commander_cut", LungeAttack.BLOW: &"commander_lunge",
	FistAttack.BLOW: &"golem_fist", FireLanesAttack.BLOW: &"golem_fist",
	ChargeAttack.BLOW: &"golem_run", ShadowSeries.BLOW: &"commander_cut",
	ThroneCharge.BLOW: &"golem_run", &"throne_claw": &"golem_fist",
	&"king_cut": &"king_cut", SlamAttack.BLOW: &"golem_fist",
	&"shovel_slam": &"golem_fist", &"shovel_sweep": &"king_cut",
}
const SPECIALS: Dictionary[StringName, StringName] = {
	&"dawn": &"special_sunrise", &"spear": &"special_horizon", &"hammer": &"special_sunfall",
	&"daggers": &"special_thousand_cuts", &"whip": &"special_comet_tail",
	&"antique_pistol": &"special_meridian"
}
const DASH := &"dash"
const RELOAD := &"pistol_reload"
const LOADED := &"pistol_loaded"
const CANDLES := &"light_trail"
const WARD := &"player_ward_block"
const HURT := &"player_hurt"
const DEATH := &"player_death"
const EMERGE := &"enemy_emerge"
const BLAST := &"bomber_blast"
const BELL := &"bell_toll"
const GATE := &"door_open"
const ARROW := &"arrow_release"
const EMBERS := &"ember_warning"
const FIRE := &"fire_burn"
const SPIKES_WARNING := &"spikes_warning"
const SPIKES := &"spikes_rise"
const FLAME_WARNING := &"flame_warning"
const ICICLE_WARNING := &"icicle_warning"
const ICICLE := &"icicle_fall"
const LEAP := &"wolf_leap"
const CRESCENT := &"ice_crescent"
const CRASH := &"golem_crash"
const KNEELING := &"commander_freeze"
const STORM := &"snowstorm"
const SHELF_WARNING := &"shelf_warning"
const SHELF := &"shelf_crash"
const WRITING := &"scribe_notes"
const COPIED_BLOW := &"commander_cut"
const PRICKED_EARS := &"librarian_listens"
const BOOK_HAMMER := &"librarian_slam"
const MIMIC_WAKES := &"mimic_wake"
const SPLIT := &"mirage_split"
const LIGHT_SWALLOWED := &"light_swallowed"
const LIGHT_BURSTS := &"light_bursts"
const INK_WARNING := &"sage_windup"
const INK := &"ink_splash"
const FIRE_BAR := &"fire_bar_loop"
const HEAD_STUCK := &"whelp_stuck"
const RAM_RUN := &"golem_run"
const ANCHOR_CHAIN := &"anchor_chain"
const ANCHOR_HIT := &"anchor_hit"
## The warden drops his chain and raises his fists.
const FISTS := &"shieldbearer_windup"
const BANNERS := &"banners_tighten"
const BALL := &"iron_ball_swing"
const CRACKS := &"terrace_cracks"
const THRONE_CREAKS := &"throne_teeter"
const THRONE_FALLS := &"throne_falls"
const SUN_RETURNS := &"sun_returns"
const CROWN := &"crown_rolls"
const SPECIAL_WINDUP := &"special_windup"
const PULL := &"black_hole_pull"
const CONFIRM := &"ui_confirm"
const MOVE := &"ui_move"
const ITEM_BOUGHT := &"shop_buy"
const HEART_BOUGHT := &"heart_buy"
const BOON := &"boon_received"
const RETURN := &"knight_returns"
const GOAL := &"goal_unlocked"
## One that burns in every run to come.
const LASTING_CANDLE := &"candle_lit"
const ROARS: Dictionary[StringName, StringName] = {
	EnemyCatalog.EMBER_GOLEM: &"golem_roar", EnemyCatalog.DAWNLESS_COMMANDER: &"commander_roar",
	EnemyCatalog.SHADOW_SAGE: &"sage_roar", EnemyCatalog.CROWNED_KING: &"king_roar",
	EnemyCatalog.GRAVEDIGGER: &"golem_roar",
}
const BURSTS: Dictionary[StringName, StringName] = {
	EnemyCatalog.EMBER_GOLEM: &"golem_burst", EnemyCatalog.DAWNLESS_COMMANDER: &"commander_fall",
	EnemyCatalog.SHADOW_SAGE: &"sage_fall", EnemyCatalog.CROWNED_KING: &"king_fall",
}
## The music of another chapter, for those without their own.
const BORROWED_MUSIC: Dictionary[StringName, StringName] = {
	ChapterCatalog.CRYPT: ChapterCatalog.FADING_CATHEDRAL}
const DEATH_INTERVAL := 0.04
const DEFEAT_FADE_SECONDS := 0.3

var _progress := ProgressSounds.new()
var _is_player_dead := false
var _focused: Control

@onready var _board: Soundboard = $Board
@onready var _ducker: Ducker = $Ducker


func _ready() -> void:
	get_viewport().gui_focus_changed.connect(_on_focus_changed)


## Call it all the time: it notices by itself what has changed.
func watch(session: RunSession) -> void:
	for sound in _progress.notice(
		session.fight.tier, session.is_special_ready, session.hearts.current, session.state):
		_board.play(sound)
	var is_in_room := session.state in [RunSession.State.FIGHTING, RunSession.State.DOOR_OPEN]
	var mood := MusicPlayer.Mood.CALM
	if is_in_room:
		mood = MusicPlayer.Mood.BOSS if session.is_boss_fight else MusicPlayer.Mood.FIGHT
	Music.play(mood, BORROWED_MUSIC.get(session.chapter.id, session.chapter.id))


func dash() -> void:
	_board.play(DASH)


func swing(sword_id: StringName, released: Swing) -> void:
	for sound in StrikeSounds.swing(sword_id, released):
		_board.play(sound, StrikeSounds.swing_boost_db(released))


## The second move of a weapon leaves its blade.
func thrown(sword_id: StringName) -> void:
	_play_all(StrikeSounds.throw(sword_id))


func recalled() -> void:
	_play_all(StrikeSounds.recall())


func landed(sword_id: StringName) -> void:
	_play_all(StrikeSounds.landing(sword_id))


func crashed() -> void:
	_play_all(StrikeSounds.crash())


func _play_all(sounds: Array[StringName]) -> void:
	for sound in sounds:
		_board.play(sound)


func slash_landed(report: StrikeReport, tier: int) -> void:
	if StrikeSounds.is_hit_heard(report):
		_board.play(StrikeSounds.hit(report), 0.0, StrikeSounds.hit_pitch(tier))


## Everything a strike of any kind does besides landing.
func strike_spread(report: StrikeReport) -> void:
	for sound in StrikeSounds.aftermath(report):
		_board.play(sound)
	var boost_db := StrikeSounds.crowd_boost_db(report.kill_count)
	var delay := 0.0
	for sound in StrikeSounds.deaths(report):
		var tween := create_tween().set_ignore_time_scale(true)
		tween.tween_callback(_board.play.bind(sound, boost_db)).set_delay(delay)
		delay += DEATH_INTERVAL


func special_started(pulls_enemies: bool) -> void:
	_ducker.duck()
	_board.play(SPECIAL_WINDUP)
	if pulls_enemies:
		_board.play(PULL)


func special_released(sword_id: StringName) -> void:
	_board.play(SPECIALS[sword_id])


func reload_started() -> void:
	_board.play(RELOAD)


func reloaded() -> void:
	_board.play(LOADED)


func candles_lit() -> void:
	_board.play(CANDLES)


func perfect_dodge() -> void:
	_board.play(WARD)


## The light of a candle raises him after his first death.
func knight_returned() -> void:
	_board.play(RETURN)


func goal_reached() -> void:
	_board.play(GOAL)


func chest_opened() -> void:
	_board.play(ITEM_BOUGHT)
	_board.play(EMERGE)


func boss_burst(kind: StringName) -> void:
	_board.play(BURSTS[kind])


## All that is left of the king.
func crown_fell() -> void:
	_board.play(CROWN)


## It breaks off soon.
func ledge_loosened(ledge: LooseLedge) -> void:
	_warn(CRACKS, ledge)
	ledge.broke_away.connect(_warn.bind(CRASH, ledge))


## What belongs to a scene of the story.
func scene_heard(sound: StringName) -> void:
	_board.play(sound)


func special_ended() -> void:
	_ducker.restore()


func player_struck(outcome: Hearts.Outcome) -> void:
	match outcome:
		Hearts.Outcome.BLOCKED:
			_board.play(WARD)
		Hearts.Outcome.HURT:
			_board.play(HURT)
		Hearts.Outcome.DIED:
			_is_player_dead = true
			_board.fade_out(DEFEAT_FADE_SECONDS)
			_board.play(DEATH)


## Listens to an enemy from now on.
func follow(enemy: Enemy, kind: StringName) -> void:
	_board.play_from(EMERGE, enemy)
	var body := EnemyCatalog.find(kind).body
	if WINDUPS.has(body):
		enemy.attack_started.connect(_warn.bind(WINDUPS[body], enemy))
	if ICE_BREAKS.has(body):
		enemy.ice_broken.connect(_warn.bind(ICE_BREAKS[body], enemy))
	if enemy is Boss:
		_follow_boss(enemy, ROARS[kind])
	if enemy is SnowWolf:
		(enemy as SnowWolf).leapt.connect(_warn.bind(LEAP, enemy))
	if enemy is StoneWhelp:
		(enemy as StoneWhelp).head_stuck.connect(_warn.bind(HEAD_STUCK, enemy))
	if enemy is RamBearer:
		(enemy as RamBearer).run_started.connect(_warn.bind(RAM_RUN, enemy))
		(enemy as RamBearer).run_ended.connect(_board.hush.bind(enemy))
	if enemy is ChainWarden:
		_follow_warden(enemy as ChainWarden)
	if enemy is BellRinger:
		(enemy as BellRinger).bell_rung.connect(_warn.bind(BELL, enemy))
	if enemy is Bomber:
		(enemy as Bomber).exploded.connect(
			func() -> void: _board.play_at(BLAST, enemy.global_position))
	if enemy is Scribe:
		(enemy as Scribe).written.connect(_warn.bind(WRITING, enemy))
		(enemy as Scribe).blow_struck.connect(_warn.bind(COPIED_BLOW, enemy).unbind(1))
	if enemy is BlindLibrarian:
		(enemy as BlindLibrarian).ears_pricked.connect(_warn.bind(PRICKED_EARS, enemy))
		(enemy as BlindLibrarian).ground_struck.connect(_warn.bind(BOOK_HAMMER, enemy).unbind(2))
	if enemy is Mimic:
		(enemy as Mimic).woke.connect(_warn.bind(MIMIC_WAKES, enemy))
	if enemy is Mirage:
		(enemy as Mirage).split.connect(_warn.bind(SPLIT, enemy).unbind(1))


func _follow_warden(warden: ChainWarden) -> void:
	warden.anchor_thrown.connect(_warn.bind(ANCHOR_CHAIN, warden))
	warden.anchor_stuck.connect(_warn.bind(ANCHOR_HIT, warden))
	warden.prey_caught.connect(_warn.bind(ANCHOR_CHAIN, warden))
	warden.fists_raised.connect(_warn.bind(FISTS, warden))


func _follow_boss(boss: Boss, roar: StringName) -> void:
	_warn(roar, boss)
	boss.roared.connect(_warn.bind(roar, boss))
	boss.blow_prepared.connect(func(blow: StringName) -> void: _warn(BOSS_WINDUPS[blow], boss))
	boss.blow_fell.connect(func(blow: StringName) -> void: _warn(BOSS_BLOWS[blow], boss))
	boss.attack_broken_off.connect(_board.hush.bind(boss))
	boss.wall_struck.connect(_on_wall_struck.bind(boss).unbind(1))
	if boss is EmberGolem:
		(boss as EmberGolem).fire_bar_lit.connect(_follow_fire_bar)
	if boss is DawnlessCommander:
		var commander := boss as DawnlessCommander
		commander.knelt.connect(_warn.bind(KNEELING, boss))
		commander.storm_rose.connect(_follow_storm)
	if boss is CrownedKing:
		_follow_king(boss as CrownedKing)
	if boss is ShadowSage:
		var sage := boss as ShadowSage
		sage.split.connect(_warn.bind(SPLIT, boss).unbind(1))
		sage.light_drawn.connect(_warn.bind(LIGHT_SWALLOWED, boss))
		sage.light_burst.connect(_warn.bind(LIGHT_BURSTS, boss))


func _follow_king(king: CrownedKing) -> void:
	king.throne_fell.connect(_warn.bind(THRONE_FALLS, king))
	king.left_open.connect(func(_seconds: float) -> void:
		if king.is_riding:
			_warn(THRONE_CREAKS, king))
	# Both break his attack off, which hushes whatever comes from him.
	king.shield_broken.connect(_announce.bind(LIGHT_BURSTS))
	king.light_flowed_back.connect(_announce.bind(SUN_RETURNS))


func _follow_fire_bar(bar: GolemFireBar) -> void:
	_warn(FLAME_WARNING, bar)
	bar.ignited.connect(_warn.bind(FIRE_BAR, bar))
	bar.died_down.connect(_board.hush.bind(bar))


## The wall ends the run, and its sound with it.
func _on_wall_struck(boss: Boss) -> void:
	_board.hush(boss)
	_warn(CRASH, boss)


func _follow_storm(storm: Snowstorm) -> void:
	_warn(STORM, storm)
	storm.calmed.connect(_board.hush.bind(storm))


func follow_threat(threat: Threat) -> void:
	# A crescent flies like an arrow, but does not sound like one.
	if threat is IceCrescent:
		_board.play_at(CRESCENT, threat.global_position)
	elif threat is Arrow:
		_board.play_at(ARROW, threat.global_position)
	elif threat is InkDrop:
		_warn(INK_WARNING, threat)
		(threat as InkDrop).ignited.connect(
			func() -> void: _board.play_at(INK, threat.global_position))
	elif threat is BurningGround:
		_warn(EMBERS, threat)
		(threat as BurningGround).ignited.connect(_warn.bind(FIRE, threat))


func follow_hazards(hazards: Array[Hazard]) -> void:
	for hazard in hazards:
		hazard.calmed.connect(_board.hush.bind(hazard))
		if hazard is TimedHazard:
			var trap := hazard as TimedHazard
			trap.phase_changed.connect(_on_phase_changed.bind(trap))
			_on_phase_changed(trap.phase, trap)
		elif hazard is FireBar:
			_warn(FIRE_BAR, hazard)
		elif hazard is SwingingBall:
			(hazard as SwingingBall).swooped.connect(_warn.bind(BALL, hazard))
			(hazard as SwingingBall).enemies_struck.connect(crashed.unbind(1))


func follow_lessons(course: LessonCourse) -> void:
	course.passed.connect(func(lesson: Lesson) -> void:
		if lesson.opens_gate:
			_board.play(GATE))


func follow_screens(
	swords: SwordSelectScreen, shop: ShopScreen, reward: RewardScreen, boons: BoonScreen
) -> void:
	swords.chosen.connect(_board.play.bind(CONFIRM).unbind(1))
	reward.chosen.connect(_board.play.bind(CONFIRM).unbind(1))
	boons.chosen.connect(_board.play.bind(BOON).unbind(1))
	shop.left.connect(_board.play.bind(CONFIRM).unbind(1))
	shop.rerolled.connect(_board.play.bind(CONFIRM))
	shop.item_bought.connect(_board.play.bind(ITEM_BOUGHT))
	shop.heart_bought.connect(_board.play.bind(HEART_BOUGHT))


## The room goes on behind the result, but it can hurt nobody any more.
func _warn(id: StringName, source: Node3D) -> void:
	if not _is_player_dead:
		_board.play_from(id, source)


## Heard everywhere, whatever becomes of the one who caused it.
func _announce(id: StringName) -> void:
	if not _is_player_dead:
		_board.play(id)


func _on_phase_changed(phase: HazardCycle.Phase, trap: TimedHazard) -> void:
	_board.hush(trap)
	match phase:
		HazardCycle.Phase.WARNING:
			_warn(_warning_of(trap), trap)
		HazardCycle.Phase.OPEN:
			if trap is FallingIcicle:
				_board.play_at(ICICLE, trap.global_position)
			elif trap is FallingShelf:
				_board.play_at(SHELF, trap.global_position)
			else:
				_warn(_strike_of(trap), trap)


func _strike_of(trap: TimedHazard) -> StringName:
	if trap is Wind:
		return STORM
	return SPIKES if trap is Spikes else FIRE


func _warning_of(trap: TimedHazard) -> StringName:
	if trap is Wind:
		return BANNERS
	if trap is FlameJet:
		return FLAME_WARNING
	if trap is FallingShelf:
		return SHELF_WARNING
	return ICICLE_WARNING if trap is FallingIcicle else SPIKES_WARNING


## A screen that opens puts the focus somewhere itself. That is not the player's move.
func _on_focus_changed(control: Control) -> void:
	if can_process() and is_instance_valid(_focused) and _focused.is_visible_in_tree():
		_board.play(MOVE)
	_focused = control
