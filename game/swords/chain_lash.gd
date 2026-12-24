class_name ChainLash
extends Node3D
## The lash of the whip: a chain of light that hangs from the grip and flies out when it strikes.
## It only shows the blow. Who is hit has been decided by the beam.

const LINK := preload("res://content/models/swords/chain_link.glb")
const BARB := preload("res://content/models/swords/chain_barb.glb")
const LENGTH := 2.1
const LINKS := 22
## As light it can grow: out to the end of the beam and home again.
const REACHING_SECONDS := 0.12
const COMING_HOME_SECONDS := 0.4
## The tip starts beside the aim and crosses the front, together with the beam.
const SWEEP_SPEED := 45.0
const SWEEP_FROM := deg_to_rad(28.0)
## Nobody runs this far in a frame: the bearer was put somewhere else.
const JUMP := 3.0

var relief := Relief.new()

var _chain := ChainPhysics.new(LINKS, LENGTH)
var _links := MultiMesh.new()
var _barb := MultiMesh.new()
var _tween: Tween


func _ready() -> void:
	_show_many(_links, LINK, LINKS)
	_show_many(_barb, BARB, 1)
	_chain.lay(global_position, _way())
	_draw()


func _process(delta: float) -> void:
	if global_position.distance_to(_chain.points[0]) > JUMP:
		_chain.lay(global_position, Vector3.DOWN)
	_chain.floor_height = relief.height_at(Ground.to_plane(global_position))
	_chain.swing(delta, global_position, _way())
	_draw()


## The sweep's sign is the beam's: positive goes to the right.
func strike(direction: Vector2, reach: float, sweep_sign: float) -> void:
	if _tween:
		_tween.kill()
	_chain.length = reach
	_chain.throw(Ground.to_world(direction.rotated(-SWEEP_FROM * sweep_sign)), reach, -SWEEP_SPEED * sweep_sign)
	_tween = create_tween()
	_tween.tween_property(_chain, "length", LENGTH, COMING_HOME_SECONDS).set_delay(REACHING_SECONDS) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


func tip() -> Vector3:
	return _chain.points[-1]


func _way() -> Vector3:
	return global_basis.y.normalized()


## Drawn in the world, because the chain does not turn with the hand.
func _show_many(many: MultiMesh, model: PackedScene, count: int) -> void:
	var original := model.instantiate()
	var mesh: MeshInstance3D = original.find_children("*", "MeshInstance3D", true, false)[0]
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = ToonLook.dressed(mesh.mesh)
	many.instance_count = count
	original.free()
	var drawn := MultiMeshInstance3D.new()
	drawn.multimesh = many
	drawn.top_level = true
	# It is made of light, and its box would have to follow it everywhere.
	drawn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drawn.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	add_child(drawn)


func _draw() -> void:
	for i in LINKS:
		var from := _chain.points[i]
		var along := _chain.points[i + 1] - from
		# Every other link lies across its neighbours.
		_links.set_instance_transform(i, Transform3D(_basis_along(along, i % 2 == 1, along.length()), from))
	var last := _chain.points[-1] - _chain.points[-2]
	_barb.set_instance_transform(0, Transform3D(_basis_along(last, false, 1.0), _chain.points[-1]))


## The models point along y and are one long.
func _basis_along(way: Vector3, is_across: bool, stretch: float) -> Basis:
	var y := way.normalized() if way.length_squared() > 0.000001 else Vector3.UP
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	return Basis(z, y * stretch, -x) if is_across else Basis(x, y * stretch, z)
