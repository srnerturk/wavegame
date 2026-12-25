class_name LineBeam
extends Beam
## A long, narrow lance of light.

const FORK_DEGREES := 20.0
## A shorter reflection would not be worth showing.
const SHORTEST_REFLECTION := 0.5
## A bullet ends at that many it strikes.
const BULLET_STRIKES := 3

var width: float:
	get:
		return _width

## Whether it ends at walls and at whoever it strikes, instead of passing through all of them.
var is_bullet: bool:
	get:
		return _is_bullet

var _width: float
var _is_bullet := false


func _init(p_reach: float, p_width: float, p_damage: int, p_is_finisher: bool = false) -> void:
	super(p_reach, p_damage, p_is_finisher)
	_width = p_width


static func bullet(p_reach: float, p_width: float, p_damage: int) -> LineBeam:
	var line := LineBeam.new(p_reach, p_width, p_damage)
	line._is_bullet = true
	return line


## The same, but no longer than this.
func ending_at(distance: float) -> LineBeam:
	return _changed(minf(_reach, distance), _width, _damage, _is_finisher)


func _changed(new_reach: float, new_width: float, new_damage: int, ends_series: bool) -> LineBeam:
	var line := LineBeam.new(new_reach, new_width, new_damage, ends_series)
	line._is_bullet = _is_bullet
	return line


func covers(origin: Vector2, direction: Vector2, target: Vector2, target_radius: float) -> bool:
	var offset := target - origin
	var along := offset.dot(direction)
	var aside := absf(offset.cross(direction))
	return (
		along >= -target_radius
		and along <= _reach + target_radius
		and aside <= _width / 2.0 + target_radius
	)


func widened(factor: float) -> Beam:
	return _changed(_reach, _width * factor, _damage, _is_finisher)


func lengthened(factor: float) -> Beam:
	return _changed(_reach * factor, _width, _damage, _is_finisher)


func forked(origin: Vector2, direction: Vector2) -> Array[PlacedBeam]:
	var turn := deg_to_rad(FORK_DEGREES)
	return [
		PlacedBeam.new(halved(), origin, direction.rotated(-turn)),
		PlacedBeam.new(halved(), origin, direction.rotated(turn)),
	]


## A line has only so much light: it goes back for as long as it had left.
func reflected(origin: Vector2, direction: Vector2, walls: WallProbe) -> PlacedBeam:
	var contact := walls.probe(origin, direction, _reach)
	if contact == null:
		return null
	var left := _reach - origin.distance_to(contact.point)
	if left < SHORTEST_REFLECTION:
		return null
	var back := _changed(left, _width, halved().damage, _is_finisher)
	return PlacedBeam.new(back, contact.point, direction.bounce(contact.normal))


func with_damage(new_damage: int) -> Beam:
	return _changed(_reach, _width, new_damage, _is_finisher)


func as_finisher() -> Beam:
	return _changed(_reach, _width, _damage, true)
