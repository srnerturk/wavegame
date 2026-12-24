class_name Room
extends Node3D
## A hand-made layout: walls, obstacles, hazards, doors and the paths enemies can walk.

signal left(through_hard_door: bool)
signal chest_opened
signal player_struck
signal enemies_struck(ids: Array[int])

const WALL_LAYER := 1
const FLOOR_LAYER := 8
const AGENT_RADIUS := 0.5
const CHEST_SCENE := preload("res://game/rooms/cursed_chest.tscn")

var hazards: Array[Hazard]:
	get:
		return _hazards

var _hazards: Array[Hazard] = []

@onready var _door: Door = $Shell/Door
@onready var _hard_door: Door = $Shell/HardDoor
@onready var _entrance: Marker3D = $Shell/Entrance
@onready var _chest_place: Marker3D = $Shell/ChestPlace


func _ready() -> void:
	_door.entered.connect(left.emit.bind(false))
	_hard_door.entered.connect(left.emit.bind(true))
	for child in get_children():
		if child is Hazard:
			_adopt(child)
	_bake_paths()


func open_doors(offers_hard_door: bool) -> void:
	for hazard in _hazards:
		hazard.shut_down()
	_door.open()
	if offers_hard_door:
		_hard_door.open()


func entrance() -> Vector3:
	return _entrance.global_position


func chest_place() -> Vector3:
	return _chest_place.global_position


func candles() -> Array[CandleLight]:
	var lights: Array[CandleLight] = []
	lights.assign(find_children("*", "CandleLight", true, false))
	return lights


func offer_chest() -> void:
	var chest: CursedChest = CHEST_SCENE.instantiate()
	chest.opened.connect(chest_opened.emit)
	_chest_place.add_child(chest)


func _adopt(hazard: Hazard) -> void:
	_hazards.append(hazard)
	hazard.player_struck.connect(player_struck.emit)
	hazard.enemies_struck.connect(enemies_struck.emit)


func _bake_paths() -> void:
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask = WALL_LAYER | FLOOR_LAYER
	mesh.agent_radius = AGENT_RADIUS
	mesh.agent_height = 1.5
	mesh.agent_max_climb = 0.25
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	var region := NavigationRegion3D.new()
	region.navigation_mesh = mesh
	add_child(region)
