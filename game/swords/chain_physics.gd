class_name ChainPhysics
extends RefCounted
## A chain that hangs from a hand: links that keep their distance, weigh something and rub on the floor.
## Works in steps of the same size, so it moves alike at every frame rate.

const STEP := 1.0 / 120.0
## After a hitch the chain slows down instead of making the game wait.
const MOST_STEPS := 8
const REPEATS := 14
const GRAVITY := 16.0
const AIR_DRAG := 2.2
## The share of its speed that a link keeps on the floor in one step.
const FLOOR_GLIDE := 0.86
## The share of a pull that is lost between the links in one step.
const RUBBING := 0.2
const THICKNESS := 0.05
## A throw needs this long to unroll.
const THROW_SECONDS := 0.07

## Can change while it swings: light has no fixed length.
var length: float
var floor_height := 0.0
## From the hand to the tip.
var points := PackedVector3Array()

var _last := PackedVector3Array()
var _way := Vector3.UP
var _time_left_over := 0.0


func _init(links: int, p_length: float) -> void:
	length = p_length
	points.resize(links + 1)
	_last.resize(links + 1)


## Puts it down in a straight line, at rest.
func lay(hand: Vector3, way: Vector3) -> void:
	for i in points.size():
		points[i] = hand + way * _pitch() * i
	_last = points.duplicate()
	_way = way


## The way is where the grip points: the first link follows it.
func swing(delta: float, hand: Vector3, way: Vector3) -> void:
	_time_left_over += delta
	var steps := floori(_time_left_over / STEP + 0.001)
	_time_left_over = maxf(0.0, _time_left_over - steps * STEP)
	steps = mini(steps, MOST_STEPS)
	var hand_before := points[0]
	var way_before := _way
	for i in range(1, steps + 1):
		var share := float(i) / steps
		_way = way_before.lerp(way, share)
		_fly()
		_hold_together(hand_before.lerp(hand, share))


## Hurls every link along the way, the tip fastest. Aside is the speed the tip has across it.
func throw(way: Vector3, reach: float, aside: float) -> void:
	var across := Vector3.UP.cross(way)
	for i in range(1, points.size()):
		var share := float(i) / (points.size() - 1)
		var speed := (points[0] + way * reach * share - points[i]) / THROW_SECONDS + across * aside * share
		_last[i] = points[i] - speed * STEP


func _pitch() -> float:
	return length / (points.size() - 1)


func _fly() -> void:
	var kept := exp(-AIR_DRAG * STEP)
	for i in range(1, points.size()):
		var here := points[i]
		var gone := (here - _last[i]) * kept
		if here.y <= floor_height + THICKNESS + 0.001:
			gone.x *= FLOOR_GLIDE
			gone.z *= FLOOR_GLIDE
		_last[i] = here
		points[i] = here + gone + Vector3.DOWN * GRAVITY * STEP * STEP


func _hold_together(hand: Vector3) -> void:
	var pitch := _pitch()
	var flown := points.duplicate()
	var lowest := floor_height + THICKNESS
	_last[0] = points[0]
	for repeat in REPEATS:
		points[0] = hand
		points[1] = points[1].lerp(hand + _way * pitch, 0.25)
		for i in range(1, points.size()):
			var apart := points[i] - points[i - 1]
			var distance := apart.length()
			if distance > pitch:
				var pull := apart * (1.0 - pitch / distance)
				# The hand does not give way.
				var share := 1.0 if i == 1 else 0.5
				points[i] -= pull * share
				points[i - 1] += pull * (1.0 - share)
	points[0] = hand
	# Whatever is still too far apart after that is pulled tight, from the hand on.
	for i in range(1, points.size()):
		points[i].y = maxf(points[i].y, lowest)
		points[i] = points[i - 1] + (points[i] - points[i - 1]).limit_length(pitch)
		_rub(i, flown[i])


## Links rub on each other: without this a chain that is drawn home would shoot past the hand like rubber.
func _rub(i: int, flown: Vector3) -> void:
	var pull := points[i] - flown
	if pull.length_squared() < 0.000001:
		return
	var way := pull.normalized()
	var speed := (points[i] - _last[i]).dot(way)
	if speed > 0.0:
		_last[i] += way * speed * RUBBING
