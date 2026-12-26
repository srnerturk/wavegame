class_name AnchorChain
extends Node3D
## The warden's anchor out of his hand, and the iron links that lead back to it. It only shows.

const ANCHOR := preload("res://content/models/anchor.glb")
const LINK := preload("res://content/models/anchor_link.glb")
const LINK_LENGTH := 0.2
const LINKS := 60
const SAG := 0.25
const FLYING_HEIGHT := 0.9
const STUCK_HEIGHT := 0.35
## Its flukes go into the floor.
const STUCK_TILT := 0.9

var _links := MultiMesh.new()
var _anchor: Node3D


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	_anchor = ANCHOR.instantiate()
	add_child(_anchor)
	ToonLook.dress(_anchor)
	var original := LINK.instantiate()
	var mesh: MeshInstance3D = original.find_children("*", "MeshInstance3D", true, false)[0]
	_links.transform_format = MultiMesh.TRANSFORM_3D
	_links.mesh = ToonLook.dressed(mesh.mesh)
	_links.instance_count = LINKS
	original.free()
	var drawn := MultiMeshInstance3D.new()
	drawn.multimesh = _links
	# It leads anywhere in the room.
	drawn.custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	add_child(drawn)


func reach(hand: Vector3, ground: Vector3, is_stuck: bool) -> void:
	var tip := ground + Vector3.UP * (STUCK_HEIGHT if is_stuck else FLYING_HEIGHT)
	var way := Ground.to_plane(tip - hand)
	# The model points along its y.
	var tilt := -PI / 2.0 - (STUCK_TILT if is_stuck else 0.0)
	_anchor.global_transform = Transform3D(Basis(Vector3.UP, -way.angle()) * Basis(Vector3.BACK, tilt), tip)
	var length := hand.distance_to(tip)
	var count := clampi(ceili(length / LINK_LENGTH), 1, LINKS)
	_links.visible_instance_count = count
	for i in count:
		var from := _point(hand, tip, float(i) / count)
		var along := _point(hand, tip, float(i + 1) / count) - from
		_links.set_instance_transform(i, Transform3D(_basis_along(along, i % 2 == 1), from))


func _point(hand: Vector3, tip: Vector3, share: float) -> Vector3:
	return hand.lerp(tip, share) + Vector3.DOWN * SAG * 4.0 * share * (1.0 - share)


## Every other link lies across its neighbours.
func _basis_along(way: Vector3, is_across: bool) -> Basis:
	var y := way.normalized() if way.length_squared() > 0.000001 else Vector3.UP
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	return Basis(z, y, -x) if is_across else Basis(x, y, z)
