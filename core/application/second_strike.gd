class_name SecondStrike
extends RefCounted
## What comes out of a second move at the moment it is used.

const FAN_BLADES := 5
const FAN_DEGREES := 13.0
## Between two scattered bullets. A full drum of six opens to a quarter turn.
const SCATTER_DEGREES := 18.0

var kind: SecondMove.Kind:
	get:
		return _move.kind

## Lights that are on their way from now on.
var flights: Array[FlyingBeam]:
	get:
		return _flights

## What strikes at once. Null when nothing does.
var swing: Swing:
	get:
		return _swing

var _move: SecondMove
var _flights: Array[FlyingBeam] = []
var _swing: Swing


## Shots are what is left in the drum, for a move that scatters them.
func _init(
	move: SecondMove, origin: Vector2, direction: Vector2, walls: WallProbe, shots := 0
) -> void:
	_move = move
	match move.kind:
		SecondMove.Kind.THROW, SecondMove.Kind.RECALL:
			_flights = [FlyingBeam.new(move, origin, direction, walls)]
		SecondMove.Kind.FAN:
			for i in FAN_BLADES:
				var turn := deg_to_rad(FAN_DEGREES * (i - (FAN_BLADES - 1) / 2.0))
				_flights.append(FlyingBeam.new(move, origin, direction.rotated(turn), walls))
		SecondMove.Kind.PULL:
			_swing = _strike_with(
				LineBeam.new(move.reach, move.width, move.damage), origin, direction, Swing.Kind.PULL)
		SecondMove.Kind.SCATTER:
			_swing = Swing.new(_scatter(shots, origin, direction), Swing.Kind.SCATTERED)


## Evenly around the aim, so that the last few still strike what is ahead.
func _scatter(shots: int, origin: Vector2, direction: Vector2) -> Array[PlacedBeam]:
	var bullet := LineBeam.bullet(_move.reach, _move.width, _move.damage)
	var bullets: Array[PlacedBeam] = []
	for i in shots:
		var turn := deg_to_rad(SCATTER_DEGREES * (i - (shots - 1) / 2.0))
		bullets.append(PlacedBeam.new(bullet, origin, direction.rotated(turn)))
	return bullets


## For a leap: the blow with which it ends.
func landing(place: Vector2) -> Swing:
	return _strike_with(BurstBeam.new(_move.width, _move.damage), place, Vector2.RIGHT, Swing.Kind.LANDING)


func _strike_with(beam: Beam, origin: Vector2, direction: Vector2, swing_kind: Swing.Kind) -> Swing:
	return Swing.new([PlacedBeam.new(beam, origin, direction)], swing_kind)
