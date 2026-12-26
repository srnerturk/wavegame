extends RefCounted
## What a player sees coming: every reddening enemy, floor warning, thing in the air and hazard, as an area on
## the ground and the time that is left. It tells nothing that the picture does not show.

## Bodies are not points, and nobody walks along the very edge of a warning.
const MARGIN := 0.2
const BODY := Player.BODY_RADIUS
## How long ahead one sees where a thing in the air, a turning bar or a swinging ball will be.
const FORESIGHT := 0.7
const ARROW_MARGIN := 0.35
const DRAIN_MARGIN := 1.8


class Danger:
	extends RefCounted
	## The same as long as it is the same blow.
	var key: int
	## Takes a place on the ground.
	var covers: Callable
	var seconds_left: float
	## It hurts already.
	var is_lasting := false
	## One has seen the archer aim before the arrow comes.
	var is_expected := false
	var is_part_of_room := false

	static func made(p_key: int, p_covers: Callable, left: float, lasting := false) -> Danger:
		var danger := Danger.new()
		danger.key = p_key
		danger.covers = p_covers
		danger.seconds_left = left
		danger.is_lasting = lasting
		return danger

	static func circle(p_key: int, center: Vector2, radius: float, left: float, lasting := false) -> Danger:
		return made(p_key, func(at: Vector2) -> bool: return at.distance_to(center) <= radius, left, lasting)

	static func lane(
		p_key: int, from: Vector2, way: Vector2, length: float, half_width: float, left: float
	) -> Danger:
		return made(p_key, func(at: Vector2) -> bool:
			var seen := (at - from).rotated(-way.angle())
			return seen.x >= -0.3 and seen.x <= length and absf(seen.y) <= half_width, left)


## Hazards that sleep now. Nobody likes to stand there.
var asleep: Array[Danger] = []

## By boss, its attacks change nothing about their marks.
var _marks: Dictionary[int, Array] = {}


func look(run: Run) -> Array[Danger]:
	var dangers: Array[Danger] = []
	asleep.clear()
	var here := Ground.to_plane(run._player.global_position)
	for enemy: Enemy in run._enemies.values():
		if enemy.is_image or enemy._ice or enemy.is_clinging or enemy.is_thrown:
			continue
		if enemy is Boss:
			_look_at_boss(enemy, dangers)
		else:
			_look_at_enemy(enemy, here, dangers)
	for threat: Threat in run.get_tree().get_nodes_in_group(Run.THREAT_GROUP):
		_look_at_threat(threat, here, dangers)
	for hazard in run._room.hazards:
		if not hazard._is_shut_down:
			var before := dangers.size()
			_look_at_hazard(hazard, dangers)
			if dangers.size() > before:
				dangers.back().is_part_of_room = true
	return dangers


func _look_at_enemy(enemy: Enemy, here: Vector2, dangers: Array[Danger]) -> void:
	var key := enemy.get_instance_id() * 8
	var from := Ground.to_plane(enemy.global_position)
	if enemy is Charger:
		var charger := enemy as Charger
		if charger._state == Charger.State.WINDING_UP:
			dangers.append(Danger.circle(
				key, from, charger.attack_range + MARGIN, charger.windup_seconds - charger._state_seconds))
	elif enemy is SnowWolf:
		var wolf := enemy as SnowWolf
		if wolf._state == SnowWolf.State.CROUCHING or wolf._state == SnowWolf.State.LEAPING:
			var left := SnowWolf.CROUCH_SECONDS - wolf._state_seconds if wolf._state == SnowWolf.State.CROUCHING else 0.0
			dangers.append(Danger.lane(
				key, from, wolf.facing, SnowWolf.LEAP_LENGTH + BODY, SnowWolf.LANE_WIDTH / 2.0 + MARGIN,
				left + from.distance_to(here) / SnowWolf.LEAP_SPEED))
	elif enemy is RamBearer:
		var ram := enemy as RamBearer
		if ram._state == RamBearer.State.PAWING or ram._state == RamBearer.State.RUNNING and not ram._has_struck:
			var left := RamBearer.PAWING_SECONDS - ram._state_seconds if ram._state == RamBearer.State.PAWING else 0.0
			dangers.append(Danger.lane(
				key, from, ram.facing, RamBearer.LONGEST_RUN, RamBearer.LANE_WIDTH / 2.0 + MARGIN,
				left + maxf(0.0, from.distance_to(here) - RamBearer.HORNS) / RamBearer.RUN_SPEED))
	elif enemy is Archer:
		var archer := enemy as Archer
		if archer._aim_seconds > 0.0:
			dangers.append(Danger.lane(
				key, from, archer.facing, 20.0, Arrow.HIT_DISTANCE + MARGIN,
				archer._aim_seconds + from.distance_to(here) / archer.arrow_speed))
	elif enemy is Bomber:
		var bomber := enemy as Bomber
		if bomber._is_lit:
			dangers.append(Danger.circle(
				key, from, Bomber.BLAST_RADIUS + MARGIN, Bomber.FUSE_SECONDS - bomber._fuse_seconds))
	elif enemy is BlindLibrarian:
		var librarian := enemy as BlindLibrarian
		if librarian._state == BlindLibrarian.State.WINDING_UP:
			dangers.append(Danger.circle(
				key, librarian._center, BlindLibrarian.RADIUS + MARGIN,
				BlindLibrarian.WINDUP_SECONDS - librarian._state_seconds))
		elif librarian._state == BlindLibrarian.State.WAVING:
			dangers.append(Danger.made(
				key + 1, _is_in_beam.bind(librarian._wave), BlindLibrarian.WAVE_SECONDS - librarian._state_seconds))
	elif enemy is Scribe:
		var scribe := enemy as Scribe
		if scribe._state == Scribe.State.WINDING_UP:
			dangers.append(Danger.made(
				key + scribe._next, _is_in_beam.bind(scribe._blow), scribe._windup() - scribe._state_seconds))
	elif enemy is Mirage:
		var mirage := enemy as Mirage
		if mirage._state == Mirage.State.WINDING_UP:
			dangers.append(Danger.circle(
				key, from, mirage.attack_range + MARGIN, mirage.windup_seconds - mirage._state_seconds))
	elif enemy is ChainWarden:
		_look_at_warden(enemy, here, dangers)


func _look_at_warden(warden: ChainWarden, here: Vector2, dangers: Array[Danger]) -> void:
	var key := warden.get_instance_id() * 8
	var from := Ground.to_plane(warden.global_position)
	var half_width := ChainWarden.CATCHES_WITHIN + MARGIN
	match warden._state:
		ChainWarden.State.SWINGING, ChainWarden.State.THROWING:
			var left := ChainWarden.SWING_SECONDS - warden._state_seconds \
				if warden._state == ChainWarden.State.SWINGING else -warden._state_seconds
			dangers.append(Danger.lane(
				key, from, warden.facing, ChainWarden.CHAIN_LENGTH, half_width,
				maxf(0.0, left + from.distance_to(here) / ChainWarden.ANCHOR_SPEED)))
		ChainWarden.State.HAULING, ChainWarden.State.WINDING_UP:
			var left := ChainWarden.BLOW_SECONDS
			if warden._state == ChainWarden.State.WINDING_UP:
				left -= warden._state_seconds
			dangers.append(Danger.circle(key + 1, from, ChainWarden.BLOW_REACH + MARGIN, left))


func _look_at_boss(boss: Boss, dangers: Array[Danger]) -> void:
	var from := Ground.to_plane(boss.global_position)
	if boss is EmberGolem:
		_look_at_fire_bar((boss as EmberGolem)._fire_bar, dangers)
	var attack := boss._attack
	if attack == null:
		return
	var key := attack.get_instance_id() * 8
	if attack is SweepAttack:
		var sweep := attack as SweepAttack
		if sweep._blow < sweep._count():
			var left := sweep._windup() - sweep._seconds
			var center := from + sweep._way * maxf(0.0, left) / sweep._windup()
			dangers.append(Danger.made(key + sweep._blow, func(at: Vector2) -> bool:
				var offset := at - center
				return offset.length() <= boss.body_radius + MARGIN or (
					offset.length() <= sweep.reach + MARGIN
					and absf(boss.facing.angle_to(offset)) <= deg_to_rad(sweep.half_angle_degrees + 5.0)), left))
	elif attack is ShadowSeries:
		var series := attack as ShadowSeries
		if series._step < ShadowSeries.WINDUPS.size():
			dangers.append(Danger.made(
				key + series._step, _is_in_beam.bind(series._blow), ShadowSeries.WINDUPS[series._step] - series._seconds))
	elif attack is ThroneCharge:
		var charge := attack as ThroneCharge
		if charge._phase != ThroneCharge.Phase.SPENT and not charge._has_struck:
			var left := ThroneCharge.WINDUP_SECONDS - charge._seconds if charge._phase == ThroneCharge.Phase.WINDING_UP else 0.0
			dangers.append(Danger.lane(
				key, from, boss.facing, ThroneCharge.LONGEST_RUN, ThroneCharge.WIDTH / 2.0 + MARGIN,
				left + maxf(0.0, boss.offset_to_prey().length() - ThroneCharge.REACH) / ThroneCharge.SPEED))
	elif attack is DrainAttack:
		dangers.append(Danger.circle(
			key, from, DrainAttack.SEIZES_WITHIN + DRAIN_MARGIN, DrainAttack.SECONDS - attack._seconds))
	else:
		_look_at_marks(attack, key, dangers)


## Everything a boss draws on the floor. How soon it comes is told by how fast it fills.
func _look_at_marks(attack: BossAttack, key: int, dangers: Array[Danger]) -> void:
	var id := attack.get_instance_id()
	if not _marks.has(id):
		_marks[id] = attack.find_children("*", "MeshInstance3D", true, false).filter(
			func(mesh: Node) -> bool: return mesh is DangerMark)
	var step: int = attack._cut if attack is DuelAttack else 0
	for mark: DangerMark in _marks[id]:
		if not mark.visible:
			continue
		var left := maxf(0.0, attack._seconds * (1.0 - mark.progress) / mark.progress) if mark.progress > 0.0 else 0.6
		dangers.append(Danger.made(key + step, _is_on_mark.bind(mark.global_transform.affine_inverse(), mark.shape, mark.size), left))


func _look_at_fire_bar(bar: GolemFireBar, dangers: Array[Danger]) -> void:
	if not bar.is_physics_processing():
		return
	var inverse := bar.global_transform.affine_inverse()
	var turn := TAU / GolemFireBar.SECONDS_PER_TURN
	dangers.append(Danger.made(bar.get_instance_id() * 8, func(at: Vector2) -> bool:
		var seen := Ground.to_plane(inverse * Ground.to_world(at))
		return _is_in_bar(seen, turn, GolemFireBar.REACH, GolemFireBar.HALF_WIDTH),
		0.0 if bar.is_burning else GolemFireBar.WARNING_SECONDS - bar._warning_seconds, true))


func _look_at_threat(threat: Threat, here: Vector2, dangers: Array[Danger]) -> void:
	var key := threat.get_instance_id() * 8
	if threat is Arrow:
		var arrow := threat as Arrow
		var from := Ground.to_plane(arrow.global_position)
		dangers.append(Danger.lane(
			key, from, arrow.direction, arrow.speed * FORESIGHT, ARROW_MARGIN + BODY,
			from.distance_to(here) / arrow.speed))
		dangers.back().is_expected = true
	elif threat is BurningGround:
		var ground := threat as BurningGround
		dangers.append(Danger.made(
			key, func(at: Vector2) -> bool:
				return ground.covers(at) or ground.covers(at + Vector2(MARGIN, 0.0)) or ground.covers(at - Vector2(MARGIN, 0.0)),
			maxf(0.0, ground.warning_seconds - ground._seconds), ground._is_burning))


func _look_at_hazard(hazard: Hazard, dangers: Array[Danger]) -> void:
	if hazard is Wind:
		return
	var key := hazard.get_instance_id() * 8
	var zone: CollisionShape3D = hazard.find_children("*", "CollisionShape3D", false, false)[0]
	var inverse := zone.global_transform.affine_inverse()
	if hazard is TimedHazard:
		var timed := hazard as TimedHazard
		if timed.phase == HazardCycle.Phase.CLOSED:
			asleep.append(Danger.made(key, _is_in_zone.bind(inverse, zone.shape), INF))
			return
		var is_open := timed.phase == HazardCycle.Phase.OPEN
		var left := 0.0 if is_open else timed.warning_seconds - timed._cycle._phase_seconds
		dangers.append(Danger.made(key, _is_in_zone.bind(inverse, zone.shape), left, is_open))
	elif hazard is FireBar:
		var turn := TAU / FireBar.SECONDS_PER_TURN * (-1.0 if (hazard as FireBar).turns_clockwise else 1.0)
		var half: Vector3 = (zone.shape as BoxShape3D).size / 2.0
		dangers.append(Danger.made(key, func(at: Vector2) -> bool:
			return _is_in_bar(Ground.to_plane(inverse * Ground.to_world(at)), turn, half.x, half.z), 0.0, true))
	elif hazard is SwingingBall:
		var ball := hazard as SwingingBall
		var radius := (zone.shape as SphereShape3D).radius + BODY + MARGIN
		var way := Ground.to_plane(ball.global_basis.x).normalized()
		var middle := Ground.to_plane(ball.global_position)
		var places: Array[Vector2] = []
		for ahead: float in [0.0, 0.2, 0.4, FORESIGHT]:
			places.append(middle + way * sin((ball._seconds + ahead) / SwingingBall.SECONDS_PER_SWING * TAU) * ball.reach)
		dangers.append(Danger.made(key, func(at: Vector2) -> bool:
			return places.any(func(place: Vector2) -> bool: return at.distance_to(place) <= radius), 0.0, true))


static func _is_in_beam(at: Vector2, blow: PlacedBeam) -> bool:
	return blow.covers(at, MARGIN)


static func _is_on_mark(at: Vector2, inverse: Transform3D, shape: FloorSeal.Shape, size: Vector2) -> bool:
	var seen := Ground.to_plane(inverse * Ground.to_world(at))
	if shape == FloorSeal.Shape.CIRCLE:
		return seen.length() <= size.x / 2.0 + MARGIN
	return absf(seen.x) <= size.x / 2.0 + MARGIN and absf(seen.y) <= size.y / 2.0 + MARGIN


static func _is_in_zone(at: Vector2, inverse: Transform3D, shape: Shape3D) -> bool:
	var seen := Ground.to_plane(inverse * Ground.to_world(at))
	if shape is BoxShape3D:
		var half: Vector3 = (shape as BoxShape3D).size / 2.0
		return absf(seen.x) <= half.x + BODY and absf(seen.y) <= half.z + BODY
	var radius: float = shape.get("radius")
	return seen.length() <= radius + BODY


## Where the bar is now, and where it will be in a moment. Seen from its middle; it turns the way rotate_y does.
static func _is_in_bar(seen: Vector2, turn: float, reach: float, half_width: float) -> bool:
	for ahead: float in [0.0, 0.12, 0.25]:
		var then := seen.rotated(turn * ahead)
		if absf(then.x) <= reach + BODY and absf(then.y) <= half_width + BODY:
			return true
	return false
