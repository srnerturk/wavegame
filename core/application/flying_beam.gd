class_name FlyingBeam
extends RefCounted
## Thrown light on its way. It passes through everybody, strikes each of them once, and ends at a wall.

var light: ThrownLight:
	get:
		return _light

var direction: Vector2:
	get:
		return _direction

## Where it is now.
var place: Vector2:
	get:
		return _origin + _direction * _travelled

var is_over: bool:
	get:
		return _travelled >= _way

var _light: ThrownLight
var _origin: Vector2
var _direction: Vector2
var _way: float
var _travelled := 0.0
var _struck: Dictionary[int, bool] = {}


func _init(p_light: ThrownLight, origin: Vector2, p_direction: Vector2, walls: WallProbe) -> void:
	_light = p_light
	_origin = origin
	_direction = p_direction
	var wall := walls.probe(origin, p_direction, p_light.reach)
	_way = origin.distance_to(wall.point) if wall else p_light.reach


## Flies on, and returns the strip it has just passed.
func advance(delta: float) -> Swing:
	var from := place
	var step := minf(ThrownLight.METRES_PER_SECOND * delta, _way - _travelled)
	_travelled += step
	var strip := LineBeam.new(step, _light.width, _light.damage)
	return Swing.new([PlacedBeam.new(strip, from, _direction)], Swing.Kind.THROWN)


func unstruck(targets: Array[ArenaSession.Target]) -> Array[ArenaSession.Target]:
	return targets.filter(func(target: ArenaSession.Target) -> bool: return not _struck.has(target.id))


func remember(report: StrikeReport) -> void:
	for hit in report.hits:
		if hit.source == StrikeReport.Source.BEAM or hit.blocked:
			_struck[hit.enemy_id] = true
