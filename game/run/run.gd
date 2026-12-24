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
}
const HIT_FREEZE := 0.03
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
const DEFEAT_PAUSE_SECONDS := 0.6
const STEEL_COLOR := Color(0.8, 0.9, 1.0)
const SPARKS := 5
const THREAT_GROUP := "threats"

@export var sword: SwordResource

var _session: RunSession
var _room: Room
var _enemies: Dictionary[int, Enemy] = {}
var _are_doors_open := false

@onready var _player: Player = $Player
@onready var _spawner: EnemySpawner = $EnemySpawner
@onready var _camera: IsoCamera = $IsoCamera
@onready var _camera_shake: CameraShake = $IsoCamera/CameraShake
@onready var _hit_stop: HitStop = $HitStop
@onready var _hud: RunHud = $RunHud
@onready var _shop_screen: ShopScreen = $ShopScreen
@onready var _reward_screen: RewardScreen = $RewardScreen
@onready var _end_screen: RunEndScreen = $RunEndScreen
@onready var _fade: Fade = $Fade


func _ready() -> void:
	_session = RunSession.new(
		sword.to_sword(),
		PhysicsWallProbe.new(get_world_3d()),
		EngineRandomSource.new(randi())
	)
	_player.slash_requested.connect(_on_slash_requested)
	_spawner.spawned.connect(_on_enemy_spawned)
	_shop_screen.left.connect(_on_shop_left)
	_reward_screen.chosen.connect(_on_reward_chosen)
	_end_screen.retried.connect(_restart)
	_enter_room()


func _physics_process(delta: float) -> void:
	_spawner.spawn(_session.tick(delta))


func _process(_delta: float) -> void:
	_hud.show_run(_session, BeamEffect.rim_color(_session.fight.tier))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		_restart()


func _restart() -> void:
	get_tree().reload_current_scene()


func _enter_room() -> void:
	if _room:
		_room.queue_free()
	_room = LAYOUTS[_session.layout].instantiate()
	_room.left.connect(_on_room_left)
	_room.player_struck.connect(_hurt_player)
	_room.enemies_struck.connect(_on_enemies_struck)
	_are_doors_open = false
	add_child(_room)
	_player.place_at(_room.entrance())
	_player.set_active(true)
	_camera.snap()


func _on_room_left(through_hard_door: bool) -> void:
	_player.set_active(false)
	_fade.through(func() -> void:
		_session.enter_door(through_hard_door)
		_show_next_step())


func _on_shop_left() -> void:
	_fade.through(func() -> void:
		_session.leave_shop()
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
			_shop_screen.open(_session.shop, _session.wallet)
		RunSession.State.REWARD:
			_reward_screen.open(_session.reward)
		RunSession.State.ENDED:
			_end_screen.show_result(_session)


func _on_enemy_spawned(enemy: Enemy, kind: StringName) -> void:
	var id := enemy.get_instance_id()
	_enemies[id] = enemy
	_session.add_enemy(id, kind)
	enemy.struck_prey.connect(_hurt_player)
	enemy.threat_released.connect(_on_threat_released)
	if enemy is Bomber:
		(enemy as Bomber).exploded.connect(_on_bomber_exploded.bind(enemy))


func _on_threat_released(threat: Threat) -> void:
	threat.add_to_group(THREAT_GROUP)
	threat.struck_prey.connect(_hurt_player)
	_room.add_child(threat)


func _on_enemies_struck(ids: Array[int]) -> void:
	_show_hits(_session.hazard_struck(ids), _session.fight.tier)


func _on_bomber_exploded(bomber: Enemy) -> void:
	var center := Ground.to_plane(bomber.global_position)
	_add_effect(
		BlastEffect.create(Bomber.BLAST_RADIUS, BlastEffect.DANGER_COLOR),
		Ground.to_world(center, BEAM_HEIGHT)
	)
	_camera_shake.shake(FINISHER_SHAKE)
	var id := bomber.get_instance_id()
	_enemies.erase(id)
	bomber.queue_free()
	if center.distance_to(Ground.to_plane(_player.global_position)) <= Bomber.BLAST_RADIUS:
		_hurt_player()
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


func _hurt_player() -> void:
	if _session.state != RunSession.State.FIGHTING or not _player.try_hurt():
		return
	var outcome := _session.player_was_hit()
	_hud.show_hit(outcome)
	_camera_shake.shake(HURT_SHAKE)
	if outcome == Hearts.Outcome.DIED:
		_lose()


func _lose() -> void:
	_hit_stop.freeze(DEATH_FREEZE)
	_player.set_active(false)
	_spawner.freeze_all()
	_shatter(_player.global_position, Vector2.ZERO, BeamEffect.core_color(0))
	_player.hide()
	create_tween().tween_callback(_end_screen.show_result.bind(_session)).set_delay(DEFEAT_PAUSE_SECONDS)


func _on_slash_requested() -> void:
	var tier := _session.fight.tier
	var swing := _session.fight.try_swing(Ground.to_plane(_player.global_position), _player.aim)
	if swing == null:
		return
	_player.clear_slash_request()
	_show_swing(swing, tier)
	_show_report(_session.strike(swing, _targets()), tier)


func _targets() -> Array[ArenaSession.Target]:
	var targets: Array[ArenaSession.Target] = []
	for id in _enemies:
		var enemy := _enemies[id]
		var place := Ground.to_plane(enemy.global_position)
		targets.append(ArenaSession.Target.new(id, place, enemy.body_radius, enemy.facing))
	return targets


func _show_swing(swing: Swing, tier: int) -> void:
	var sweep_sign := _player.play_swing()
	for placed in swing.beams:
		var is_reflected := placed.origin != swing.main.origin
		var delay := REFLECTION_DELAY if is_reflected else 0.0
		var place := Ground.to_world(placed.origin)
		_add_effect(BeamEffect.create(placed, tier, sweep_sign, delay), place)
		if is_reflected:
			_add_effect(
				BlastEffect.create(REFLECTION_FLASH_RADIUS, BeamEffect.rim_color(tier)),
				place + Vector3.UP * BEAM_HEIGHT
			)


func _show_report(report: StrikeReport, tier: int) -> void:
	if report.hits.is_empty():
		return
	_hit_stop.freeze(FINISHER_FREEZE if report.is_finisher else HIT_FREEZE)
	_camera_shake.shake(FINISHER_SHAKE if report.is_finisher else HIT_SHAKE)
	for center in report.blast_centers:
		_add_effect(
			BlastEffect.create(DeathBlast.RADIUS, BlastEffect.BLAST_COLOR),
			Ground.to_world(center, BEAM_HEIGHT)
		)
	_show_hits(report, tier)


func _show_hits(report: StrikeReport, tier: int) -> void:
	for hit in report.hits:
		_show_hit(hit, tier)
	_open_doors_if_cleared()


func _open_doors_if_cleared() -> void:
	if _are_doors_open or _session.state != RunSession.State.DOOR_OPEN:
		return
	_are_doors_open = true
	get_tree().call_group(THREAT_GROUP, "queue_free")
	_room.open_doors(_session.offers_hard_door)
	_hud.announce("DOOR_OPEN")


func _show_hit(hit: StrikeReport.Hit, tier: int) -> void:
	var enemy := _enemies[hit.enemy_id]
	var place := enemy.global_position
	var away := Ground.to_plane(place - _player.global_position).normalized()
	if hit.blocked:
		_shatter(place, -away, STEEL_COLOR, SPARKS)
		return
	if hit.broke_shield:
		enemy.lose_shield()
		_shatter(place, away, STEEL_COLOR)
	if hit.died:
		_show_death(hit, place, away, tier)
		_enemies.erase(hit.enemy_id)
		enemy.queue_free()
		return
	enemy.knock_back(away)
	if hit.slow_seconds > 0.0:
		enemy.slow(hit.slow_seconds)


func _show_death(hit: StrikeReport.Hit, place: Vector3, away: Vector2, tier: int) -> void:
	_shatter(place, away, BeamEffect.core_color(tier))
	_add_effect(
		FloatingScore.create(hit.points_awarded, hit.multiplier, BeamEffect.rim_color(tier)),
		place + Vector3.UP * SCORE_HEIGHT
	)


func _shatter(
	place: Vector3, direction: Vector2, color: Color, shards: int = ShatterEffect.SHARDS
) -> void:
	_add_effect(
		ShatterEffect.create(direction, color, shards), place + Vector3.UP * SHATTER_HEIGHT
	)


func _add_effect(effect: Node3D, place: Vector3) -> void:
	effect.position = place
	add_child(effect)
