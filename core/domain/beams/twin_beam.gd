class_name TwinBeam
extends Beam
## Two narrow blades that part from each other.

var width: float:
	get:
		return _width

## The angle between the two.
var spread_degrees: float:
	get:
		return _spread_degrees

var _width: float
var _spread_degrees: float


func _init(
	p_reach: float, p_width: float, p_spread_degrees: float, p_damage: int, p_is_finisher: bool = false
) -> void:
	super(p_reach, p_damage, p_is_finisher)
	_width = p_width
	_spread_degrees = p_spread_degrees


## Each blade on its own.
func blades(origin: Vector2, direction: Vector2) -> Array[PlacedBeam]:
	var blade := LineBeam.new(_reach, _width, _damage, _is_finisher)
	var turn := deg_to_rad(_spread_degrees) / 2.0
	return [
		PlacedBeam.new(blade, origin, direction.rotated(-turn)),
		PlacedBeam.new(blade, origin, direction.rotated(turn)),
	]


func covers(origin: Vector2, direction: Vector2, target: Vector2, target_radius: float) -> bool:
	return blades(origin, direction).any(
		func(blade: PlacedBeam) -> bool: return blade.covers(target, target_radius))


func widened(factor: float) -> Beam:
	return TwinBeam.new(_reach, _width * factor, _spread_degrees, _damage, _is_finisher)


func lengthened(factor: float) -> Beam:
	return TwinBeam.new(_reach * factor, _width, _spread_degrees, _damage, _is_finisher)


## One more blade on the outside of each.
func forked(origin: Vector2, direction: Vector2) -> Array[PlacedBeam]:
	var turn := deg_to_rad(_spread_degrees / 2.0 + LineBeam.FORK_DEGREES)
	var side := LineBeam.new(_reach, _width, halved().damage, _is_finisher)
	return [
		PlacedBeam.new(side, origin, direction.rotated(-turn)),
		PlacedBeam.new(side, origin, direction.rotated(turn)),
	]


func reflected(origin: Vector2, direction: Vector2, walls: WallProbe) -> PlacedBeam:
	var contact := walls.probe(origin, direction, _reach)
	if contact == null:
		return null
	return PlacedBeam.new(halved(), contact.point, direction.bounce(contact.normal))


func with_damage(new_damage: int) -> Beam:
	return TwinBeam.new(_reach, _width, _spread_degrees, new_damage, _is_finisher)


func as_finisher() -> Beam:
	return TwinBeam.new(_reach, _width, _spread_degrees, _damage, true)
