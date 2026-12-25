class_name FlyingBeam
extends RefCounted
## Thrown light on its way. It passes through everybody, strikes each of them once, and ends at a wall.
## One that can be recalled stays there, and strikes everybody again on its way back to the hand.

enum Phase { OUTBOUND, STUCK, RETURNING, OVER }

const METRES_PER_SECOND := 22.0
## Whoever forgets it gets it back after this long.
const PATIENCE_SECONDS := 2.5

var move: SecondMove:
	get:
		return _move

var direction: Vector2:
	get:
		return _direction

## Where it is now.
var place: Vector2:
	get:
		return _place

var is_stuck: bool:
	get:
		return _phase == Phase.STUCK

var is_over: bool:
	get:
		return _phase == Phase.OVER

var _move: SecondMove
var _direction: Vector2
var _place: Vector2
var _way_left: float
var _phase := Phase.OUTBOUND
var _stuck_seconds := 0.0
var _struck: Dictionary[int, bool] = {}


func _init(p_move: SecondMove, origin: Vector2, p_direction: Vector2, walls: WallProbe) -> void:
	_move = p_move
	_place = origin
	_direction = p_direction
	var wall := walls.probe(origin, p_direction, p_move.reach)
	_way_left = origin.distance_to(wall.point) if wall else p_move.reach


## Flies on, and returns the strip it has just passed. Null while it only waits.
## The hand is where a recalled one goes.
func advance(delta: float, hand := Vector2.ZERO) -> Swing:
	match _phase:
		Phase.STUCK:
			_stuck_seconds += delta
			if _stuck_seconds >= PATIENCE_SECONDS:
				recall()
			return null
		Phase.RETURNING:
			_way_left = _place.distance_to(hand)
			if _way_left > 0.0:
				_direction = _place.direction_to(hand)
	var from := _place
	var step := minf(METRES_PER_SECOND * delta, _way_left)
	_place += _direction * step
	_way_left -= step
	if _way_left <= 0.0:
		var stays := _phase == Phase.OUTBOUND and _move.kind == SecondMove.Kind.RECALL
		_phase = Phase.STUCK if stays else Phase.OVER
	var strip := LineBeam.new(step, _move.width, _move.damage)
	return Swing.new([PlacedBeam.new(strip, from, _direction)], Swing.Kind.THROWN)


func recall() -> void:
	if is_stuck:
		_phase = Phase.RETURNING
		_struck.clear()


func unstruck(targets: Array[ArenaSession.Target]) -> Array[ArenaSession.Target]:
	return targets.filter(func(target: ArenaSession.Target) -> bool: return not _struck.has(target.id))


func remember(report: StrikeReport) -> void:
	for hit in report.hits:
		if hit.source == StrikeReport.Source.BEAM or hit.blocked:
			_struck[hit.enemy_id] = true
