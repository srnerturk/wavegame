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
	EnemyCatalog.SNOW_WOLF: &"swarm_windup",
	EnemyCatalog.SHIELDBEARER: &"shieldbearer_windup",
	EnemyCatalog.ARCHER: &"archer_aim",
	EnemyCatalog.RAMPART_ARCHER: &"archer_aim",
	EnemyCatalog.BOMBER: &"bomber_fuse",
	EnemyCatalog.DAWNLESS_COMMANDER: &"shieldbearer_windup",
}
const SPECIALS: Dictionary[StringName, StringName] = {
	&"dawn": &"special_sunrise", &"spear": &"special_horizon", &"hammer": &"special_sunfall",
	&"daggers": &"special_thousand_cuts", &"whip": &"special_comet_tail"
}
const SPELLS: Dictionary[StringName, StringName] = {
	Spell.ICE_WAVE: &"ice_chill", Spell.FLAME_WAVE: &"ember_seed_blast"
}
const DASH := &"dash"
const WARD := &"player_ward_block"
const HURT := &"player_hurt"
const DEATH := &"player_death"
const EMERGE := &"enemy_emerge"
const BLAST := &"bomber_blast"
const BELL := &"bell_toll"
const ARROW := &"arrow_release"
const EMBERS := &"ember_warning"
const FIRE := &"fire_burn"
const SPIKES_WARNING := &"spikes_warning"
const SPIKES := &"spikes_rise"
const FLAME_WARNING := &"flame_warning"
const ICICLE := &"mirror_flash"
const FIRE_BAR := &"fire_bar_loop"
const SPECIAL_WINDUP := &"special_windup"
const PULL := &"black_hole_pull"
const CONFIRM := &"ui_confirm"
const MOVE := &"ui_move"
const ITEM_BOUGHT := &"shop_buy"
const HEART_BOUGHT := &"heart_buy"
const ROARS: Dictionary[StringName, StringName] = {
	EnemyCatalog.EMBER_GOLEM: &"golem_roar", EnemyCatalog.DAWNLESS_COMMANDER: &"commander_call"
}
const BURSTS: Dictionary[StringName, StringName] = {
	EnemyCatalog.EMBER_GOLEM: &"golem_burst", EnemyCatalog.DAWNLESS_COMMANDER: &"commander_fall"
}
const DEATH_INTERVAL := 0.04
const DEFEAT_FADE_SECONDS := 0.3

var _progress := ProgressSounds.new()
var _is_player_dead := false
var _focused: Control

@onready var _board: Soundboard = $Board
@onready var _ducker: Ducker = $Ducker


func _ready() -> void:
	Music.play(MusicPlayer.Mood.CALM)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)


## Call it all the time: it notices by itself what has changed.
func watch(session: RunSession) -> void:
	for sound in _progress.notice(
		session.fight.tier, session.is_special_ready, session.hearts.current, session.state):
		_board.play(sound)
	var is_in_room := session.state in [RunSession.State.FIGHTING, RunSession.State.DOOR_OPEN]
	Music.play(MusicPlayer.Mood.FIGHT if is_in_room else MusicPlayer.Mood.CALM)


func dash() -> void:
	_board.play(DASH)


func swing(sword_id: StringName, released: Swing) -> void:
	for sound in StrikeSounds.swing(sword_id, released):
		_board.play(sound, StrikeSounds.swing_boost_db(released))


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


func spell_cast(spell_id: StringName) -> void:
	_board.play(SPELLS[spell_id])


func perfect_dodge() -> void:
	_board.play(WARD)


func goal_reached() -> void:
	_board.play(ITEM_BOUGHT)


func chest_opened() -> void:
	_board.play(ITEM_BOUGHT)
	_board.play(EMERGE)


func boss_burst(kind: StringName) -> void:
	_board.play(BURSTS[kind])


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
	if enemy is Boss:
		_warn(ROARS[kind], enemy)
		(enemy as Boss).roared.connect(_warn.bind(ROARS[kind], enemy))
	if enemy is BellRinger:
		(enemy as BellRinger).bell_rung.connect(_warn.bind(BELL, enemy))
	if enemy is Bomber:
		(enemy as Bomber).exploded.connect(
			func() -> void: _board.play_at(BLAST, enemy.global_position))


func follow_threat(threat: Threat) -> void:
	if threat is Arrow:
		_board.play_at(ARROW, threat.global_position)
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


func follow_screens(
	swords: SwordSelectScreen, shop: ShopScreen, reward: RewardScreen, spells: SpellScreen
) -> void:
	swords.chosen.connect(_board.play.bind(CONFIRM).unbind(1))
	reward.chosen.connect(_board.play.bind(CONFIRM).unbind(1))
	spells.chosen.connect(_board.play.bind(CONFIRM).unbind(1))
	shop.left.connect(_board.play.bind(CONFIRM).unbind(1))
	shop.rerolled.connect(_board.play.bind(CONFIRM))
	shop.item_bought.connect(_board.play.bind(ITEM_BOUGHT))
	shop.heart_bought.connect(_board.play.bind(HEART_BOUGHT))


## The room goes on behind the result, but it can hurt nobody any more.
func _warn(id: StringName, source: Node3D) -> void:
	if not _is_player_dead:
		_board.play_from(id, source)


func _on_phase_changed(phase: HazardCycle.Phase, trap: TimedHazard) -> void:
	_board.hush(trap)
	match phase:
		HazardCycle.Phase.WARNING:
			_warn(FLAME_WARNING if trap is FlameJet else SPIKES_WARNING, trap)
		HazardCycle.Phase.OPEN:
			if trap is FallingIcicle:
				_board.play_at(ICICLE, trap.global_position)
			else:
				_warn(SPIKES if trap is Spikes else FIRE, trap)


## A screen that opens puts the focus somewhere itself. That is not the player's move.
func _on_focus_changed(control: Control) -> void:
	if can_process() and is_instance_valid(_focused) and _focused.is_visible_in_tree():
		_board.play(MOVE)
	_focused = control
