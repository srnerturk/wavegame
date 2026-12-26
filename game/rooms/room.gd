class_name Room
extends Node3D
## A hand-made layout: walls, obstacles, hazards, doors and the paths enemies can walk.

signal left(through_hard_door: bool)
signal chest_opened
signal player_struck
signal enemies_struck(ids: Array[int])

const WALL_LAYER := 1
const FLOOR_LAYER := 8
## Stops whoever walks, but neither light nor arrows.
const EDGE_LAYER := 16
## Stops whoever walks, too. Whoever is thrown against it falls out of the world.
const BROKEN_LAYER := 32
const USUAL_SIZE := Vector2(20.0, 14.0)
const AGENT_RADIUS := 0.5
const GUEST_OFFSET := Vector3(-2.8, 0.0, 1.5)
const CHEST_SCENE := preload("res://game/rooms/cursed_chest.tscn")

## From wall to wall.
@export var size := USUAL_SIZE
## How far paths keep from walls. Enemies turn to the next corner of their path early, so beside long
## balustrades the widest ones need more than usual, or they stay caught on the end.
@export var path_clearance := AGENT_RADIUS

var relief: Relief
var broken_edges: BrokenEdges
## Which of its candles burn.
var dark_candles: DarkCandles
var hazards: Array[Hazard]:
	get:
		return _hazards

var _hazards: Array[Hazard] = []
## Where one can walk.
var _ways := NavigationRegion3D.new()

## How the room lights up while the fight is won.
@onready var awakening: RoomAwakening = $Shell/Awakening
@onready var haze: PartingMist = $Shell/Haze
@onready var _door: Door = $Shell/Door
@onready var _hard_door: Door = $Shell/HardDoor
@onready var _entrance: Marker3D = $Shell/Entrance
@onready var _chest_place: Marker3D = $Shell/ChestPlace


func _ready() -> void:
	_door.entered.connect(left.emit.bind(false))
	_hard_door.entered.connect(left.emit.bind(true))
	var rises: Array[Relief.Rise] = []
	for child in get_children():
		if child is Hazard:
			_adopt(child)
	for ground: RaisedGround in find_children("*", "RaisedGround", true, false):
		rises.append(ground.to_rise())
	var ice: Array[Rect2] = []
	for sheet: IceSheet in find_children("*", "IceSheet", true, false):
		ice.append(sheet.to_area())
	relief = Relief.new(rises, ice)
	for hazard in _hazards:
		hazard.stand_at(relief.height_at(Ground.to_plane(hazard.global_position)))
	for ledge in loose_ledges():
		ledge.broke_away.connect(_measure_floor)
	awakening.standing = candelabra()
	dark_candles = DarkCandles.new(_places_of(candelabra()))
	add_child(_ways)
	_measure_floor()


func open_doors(offers_hard_door: bool) -> void:
	for hazard in _hazards:
		hazard.shut_down()
	_door.open()
	if offers_hard_door:
		_hard_door.open()


func entrance() -> Vector3:
	return _entrance.global_position


## Beside the door, out of the way.
func guest_place() -> Vector3:
	var place := _door.global_position + GUEST_OFFSET
	place.y = relief.height_at(Ground.to_plane(place - global_position)) + global_position.y
	return place


## Where the candle maker waits from the start, if the room has such a place.
func maker_place() -> Vector3:
	var place: Node3D = get_node_or_null("MakerPlace")
	return place.global_position if place else guest_place()


## Where enemies come out in one part of a room that is walked section by section, counted from 1.
## The first ones are the best places for whoever fights from afar.
func lesson_entries(section: int) -> Array[Vector3]:
	var entries: Array[Vector3] = []
	var parent := get_node_or_null("LessonEntries/Section%d" % section)
	if parent:
		entries.assign(parent.get_children().map(func(entry: Node3D) -> Vector3: return entry.global_position))
	return entries


## Opens the next closed gate, if there is one. The way behind it can be walked from now on, and light comes with it.
func open_gate() -> void:
	var gates := find_children("*", "IronGate", false, false)
	var next := gates.find_custom(func(gate: IronGate) -> bool: return not gate.is_open)
	if next < 0:
		return
	(gates[next] as IronGate).open()
	_bake_paths()
	awakening.follow(float(next + 1) / (gates.size() + 1))


func chest_place() -> Vector3:
	return _chest_place.global_position


func candles() -> Array[CandleLight]:
	var lights: Array[CandleLight] = []
	lights.assign(find_children("*", "CandleLight", true, false))
	return lights


## The candles that stand in the fight.
func candelabra() -> Array[VotiveCandles]:
	var stands: Array[VotiveCandles] = []
	stands.assign(find_children("*", "VotiveCandles", false, false))
	return stands


## Returns those that a blow has just lit.
func light_candles(swing: Swing) -> Array[VotiveCandles]:
	var lit: Array[VotiveCandles] = []
	for index in dark_candles.light(swing):
		lit.append(candelabra()[index])
		lit.back().kindle()
	return lit


## The boss and its shadows put candles out and light them again. Here they look the way the rules say.
func show_candles() -> void:
	var stands := candelabra()
	for i in stands.size():
		if stands[i].is_lit and not dark_candles.is_lit(i):
			stands[i].snuff()
		elif not stands[i].is_lit and dark_candles.is_lit(i):
			stands[i].kindle()


func snuff_candle(stand: VotiveCandles) -> void:
	dark_candles.go_out(candelabra().find(stand))


## Halfway between two candles that stand next to each other.
func place_between_candles() -> Vector3:
	var stands := candelabra()
	var first := randi() % stands.size()
	var others := stands.filter(func(stand: VotiveCandles) -> bool: return stand != stands[first])
	others.sort_custom(func(a: VotiveCandles, b: VotiveCandles) -> bool:
		return (
			a.global_position.distance_to(stands[first].global_position)
			< b.global_position.distance_to(stands[first].global_position)))
	return (stands[first].global_position + (others[0] as VotiveCandles).global_position) / 2.0


## The parts of its floor that can still break off.
func loose_ledges() -> Array[LooseLedge]:
	var ledges: Array[LooseLedge] = []
	ledges.assign(find_children("*", "LooseLedge", false, false).filter(
		func(ledge: LooseLedge) -> bool: return ledge.is_loose))
	return ledges


## Whether a candle that the knight has lit tells the truth here.
func is_in_candle_light(place: Vector3) -> bool:
	return dark_candles.shine_on(Ground.to_plane(place))


## The fight is won.
func celebrate() -> void:
	awakening.flood()
	dark_candles.light_all()
	for stand in candelabra():
		stand.kindle()
	for water: ShallowWater in find_children("*", "ShallowWater", true, false):
		water.drain()


func offer_chest() -> void:
	var chest: CursedChest = CHEST_SCENE.instantiate()
	chest.opened.connect(chest_opened.emit)
	_chest_place.add_child(chest)


func _adopt(hazard: Hazard) -> void:
	_hazards.append(hazard)
	hazard.player_struck.connect(player_struck.emit)
	hazard.enemies_struck.connect(enemies_struck.emit)


func _places_of(stands: Array[VotiveCandles]) -> Array[Vector2]:
	var places: Array[Vector2] = []
	places.assign(stands.map(
		func(stand: VotiveCandles) -> Vector2: return Ground.to_plane(stand.global_position)))
	return places


## Where it ends, and where one can walk on it.
func _measure_floor() -> void:
	var gaps: Array[BrokenEdges.Gap] = []
	for parapet: Parapet in find_children("*", "Parapet", true, false):
		gaps.append_array(parapet.gaps())
	broken_edges = BrokenEdges.new(gaps)
	_bake_paths()


func _bake_paths() -> void:
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = WALL_LAYER | FLOOR_LAYER | EDGE_LAYER
	mesh.agent_radius = path_clearance
	mesh.agent_height = 1.5
	mesh.agent_max_climb = 0.25
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	_ways.navigation_mesh = mesh
