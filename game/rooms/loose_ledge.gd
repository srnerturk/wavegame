class_name LooseLedge
extends Node3D
## An outer strip of the floor that hangs loose, with a balustrade around it. It trembles, reddens and sheds
## dust, then it falls into the clouds. The deep lies towards its -Z, and its place is where the floor ends then.

## The floor behind it ends here from now on.
signal broke_away

const WARNING_SECONDS := 1.5
const DEPTH := 4.0
## A slab is this long and carries this many pieces of the balustrade.
const SLAB := 4.0
const PIECES_PER_SLAB := 2
const MODEL := preload("res://content/models/dungeon/palace_ledge.glb")
const SIDE_RAIL := "=="
## Its sides lie a hair lower, or their copings would flicker where they cross another one.
const SIDE_DROP := -0.01
const HEAT_COLOR := Color(1.0, 0.1, 0.04)
const FIRST_HEAT := 0.3
const MOST_HEAT := 0.6
const LEAST_TREMBLE := 0.008
const MOST_TREMBLE := 0.035
const GRAVITY := 17.0
const TILT_PER_SECOND := 0.22
const DUST_COLOR := Color(0.8, 0.76, 0.88, 0.8)
const DUST_PER_METRE := 5
const DUST_SECONDS := 0.9
## Between a body and the new edge.
const CLEARANCE := 0.1
const BODIES := 6

enum State { LOOSE, TREMBLING, FALLING, GONE }

## The balustrade at its outer end, one sign for each piece: "=" is whole and "~" is broken.
@export var rail := "~~=="

var is_loose: bool:
	get:
		return _state == State.LOOSE
var outward: Vector2:
	get:
		return Ground.to_plane(-global_basis.z).normalized()
## How far the warning is, from 0 to 1.
var heat: float:
	get:
		return clampf(_seconds / WARNING_SECONDS, 0.0, 1.0) if _state == State.TREMBLING else 0.0

var _state := State.LOOSE
var _seconds := 0.0
var _speed := 0.0
var _length := 0.0
## Everything one sees of it.
var _part := Node3D.new()
var _floor: StaticBody3D
var _area := Area3D.new()
var _coat := StandardMaterial3D.new()
var _dust: CPUParticles3D


func _ready() -> void:
	_length = rail.length() * Parapet.PIECE
	_part.name = "Part"
	add_child(_part)
	for i in rail.length() / PIECES_PER_SLAB:
		var slab: Node3D = MODEL.instantiate()
		slab.position = Vector3((i + 0.5) * SLAB - _length / 2.0, 0.0, -DEPTH / 2.0)
		_part.add_child(slab)
		ToonLook.dress(slab)
	_add_rail(_part, rail, Vector3(0.0, 0.0, -DEPTH), 0.0)
	_add_rail(_part, SIDE_RAIL, Vector3(_length / 2.0, SIDE_DROP, -DEPTH / 2.0), -PI / 2.0)
	_add_rail(_part, SIDE_RAIL, Vector3(-_length / 2.0, SIDE_DROP, -DEPTH / 2.0), PI / 2.0)
	_floor = StaticBody3D.new()
	_floor.collision_layer = Room.FLOOR_LAYER
	_floor.collision_mask = 0
	_floor.add_child(_box(0.2, -0.1))
	add_child(_floor)
	_area.collision_layer = 0
	_area.collision_mask = BODIES
	_area.monitorable = false
	_area.add_child(_box(2.0, 1.0))
	add_child(_area)
	_coat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_coat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_dust = _create_dust()
	add_child(_dust)


func break_off() -> void:
	if not is_loose:
		return
	_state = State.TREMBLING
	_dust.emitting = true
	for mesh: MeshInstance3D in _part.find_children("*", "MeshInstance3D", true, false):
		# Only stone glows, not the light that lies on it.
		if mesh.mesh is ArrayMesh:
			mesh.material_overlay = _coat


func _physics_process(delta: float) -> void:
	match _state:
		State.LOOSE:
			return
		State.TREMBLING:
			_seconds += delta
			_tremble()
			if _seconds >= WARNING_SECONDS:
				_fall()
			return
		State.FALLING:
			_sink(delta)
	# A leap may still come down where the floor was.
	_clear()


func _tremble() -> void:
	_coat.albedo_color = Color(HEAT_COLOR, lerpf(FIRST_HEAT, MOST_HEAT, heat))
	var reach := lerpf(LEAST_TREMBLE, MOST_TREMBLE, heat)
	_part.position = Vector3(randf_range(-reach, reach), randf_range(-reach, 0.0), randf_range(-reach, reach))


func _fall() -> void:
	_state = State.FALLING
	_dust.emitting = false
	_floor.free()
	for parapet: Parapet in _part.find_children("*", "Parapet", false, false):
		parapet.let_go()
	_add_rail(self, Parapet.GAP.repeat(rail.length()), Vector3.ZERO, 0.0)
	broke_away.emit()


func _sink(delta: float) -> void:
	_speed += GRAVITY * delta
	_part.position += Vector3.DOWN * _speed * delta
	_part.rotation.x -= TILT_PER_SECOND * delta
	if _part.position.y > FallEffect.CLOUDS:
		return
	_state = State.GONE
	var ring := BlastEffect.create(_length / 3.0, FallEffect.SPLASH_COLOR)
	ring.position = Vector3(0.0, FallEffect.CLOUDS, -DEPTH / 2.0)
	add_child(ring)
	_part.queue_free()


## Nobody is left standing on air: the knight and a boss are back on the floor, everybody else goes over.
func _clear() -> void:
	for body in _area.get_overlapping_bodies():
		if body is Player:
			(body as Player).place_at(_safe_place(body, Player.BODY_RADIUS))
		elif body is Boss or _distance_inside(body) > 0.0:
			body.global_position = _safe_place(body, (body as Enemy).body_radius)
		else:
			_send_over(body)


func _send_over(enemy: Enemy) -> void:
	var is_on_its_way_down := enemy.edge != Vector2.ZERO and not enemy.is_clinging
	if is_on_its_way_down:
		return
	# It may be in the air, or hang on the edge that has just fallen.
	enemy.throw_back(Vector2.ZERO)
	enemy.edge = outward
	enemy.went_over.emit(outward)
	if enemy.is_clinging:
		enemy.global_position = _safe_place(enemy, enemy.body_radius)


func _distance_inside(body: Node3D) -> float:
	return to_local(body.global_position).z


func _safe_place(body: Node3D, radius: float) -> Vector3:
	var place := to_local(body.global_position)
	place.z = maxf(place.z, radius + CLEARANCE)
	return to_global(place)


func _add_rail(holder: Node3D, pieces: String, place: Vector3, turn: float) -> void:
	var parapet := Parapet.new()
	parapet.pieces = pieces
	parapet.position = place
	parapet.rotation.y = turn
	holder.add_child(parapet)


func _box(height: float, middle: float) -> CollisionShape3D:
	var box := BoxShape3D.new()
	box.size = Vector3(_length, height, DEPTH)
	var shape := CollisionShape3D.new()
	shape.shape = box
	shape.position = Vector3(0.0, middle, -DEPTH / 2.0)
	return shape


## Out of the crack that opens behind it.
func _create_dust() -> CPUParticles3D:
	var dust := Parapet.create_dust(_length, DUST_COLOR)
	dust.emitting = false
	dust.preprocess = 0.0
	dust.amount = roundi(_length * DUST_PER_METRE)
	dust.lifetime = DUST_SECONDS
	dust.position = Vector3.UP * 0.05
	dust.direction = Vector3.UP
	dust.spread = 40.0
	dust.initial_velocity_min = 0.6
	dust.initial_velocity_max = 1.8
	return dust
