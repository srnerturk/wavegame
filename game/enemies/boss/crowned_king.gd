class_name CrownedKing
extends Boss
## The boss of the broken palace. He rides his walking throne, then stands up behind a shield of light, and in
## the end he pulls the last light out of the knight.

## He cannot defend himself for this long.
signal left_open(seconds: float)
## It collapses under him, and he stands up.
signal throne_fell
signal shield_broken
## His slam was too much for the terrace.
signal terrace_struck
## A piece of the knight's light is on its way to him.
signal light_pulled
signal light_flowed_back
## His throne lies on the ground, and he has to stand.
signal stood_up

const SWORD := preload("res://content/models/swords/royal.glb")
const SEAT := "seat"
## Where the seat holds his feet, seen from the throne.
const SEATED := Vector3(0.08, 0.0, 0.0)
const SIT := &"sit"
const RISE := &"rise"
const REELING := &"drain"
const COLLAPSE := &"collapse"
const TEETER := &"teeter"
const RISING_SECONDS := 1.3
const STEP_AHEAD := 1.0
const LEANING_SECONDS := 0.15
const ON_FOOT_RADIUS := 0.55
const SHIELD_BREAK_SECONDS := 2.2
const THRONE_LIES_SECONDS := 2.6
## What the two bodies do when a boss roars.
const THRONE_ROAR := &"windup"
const KING_ROAR := &"call"

## Null unless he is on foot.
var light_shield: LightShield
var is_riding: bool:
	get:
		return _body == _throne

var _open_seconds := 0.0
var _was_shielded := false

@onready var _throne := _body
@onready var _king: CharacterModel = $King
@onready var _halo: Node3D = $Halo


func _ready() -> void:
	super()
	_king.hold(SWORD)
	_king.rest_in(SIT)
	seat(_king, _throne)
	for slam: SlamAttack in find_children("*", "SlamAttack", false, false):
		slam.landed.connect(terrace_struck.emit)


func perform(action: StringName) -> void:
	if action == ROAR:
		action = THRONE_ROAR if is_riding else KING_ROAR
	super(action)


func rest_in(loop: StringName) -> void:
	_body.rest_in(loop)


func knock_back(direction: Vector2, distance := KNOCKBACK_DISTANCE, weight := 1.0) -> void:
	super(direction, distance, weight)
	if is_riding:
		_king.flash()


## Does nothing for a while but sway.
func leave_open(seconds: float) -> void:
	_drop_attack()
	_open_seconds = seconds
	rest_in(TEETER if is_riding else REELING)
	left_open.emit(seconds)


## The front paws of the throne have lost the floor.
func hang_over(seconds: float, distance: float) -> void:
	leave_open(seconds)
	create_tween().tween_property(_body, "position", Ground.to_world(facing * distance), LEANING_SECONDS)


## The blow that ends him is the first that moves him.
func fall() -> void:
	set_physics_process(false)
	_drop_attack()
	_body.move(Vector2.ZERO)
	_halo.hide()


func _physics_process(delta: float) -> void:
	super(delta)
	var is_shielded := light_shield != null and light_shield.is_up
	_halo.visible = is_shielded
	if _was_shielded and light_shield and not is_shielded:
		shield_broken.emit()
		leave_open(SHIELD_BREAK_SECONDS)
	_was_shielded = is_shielded


func _act(delta: float) -> void:
	if _open_seconds > 0.0:
		_open_seconds -= delta
		if _open_seconds <= 0.0:
			_recover()
	else:
		super(delta)


func _recover() -> void:
	_open_seconds = 0.0
	_body.position = Vector3.ZERO
	rest_in(CharacterModel.IDLE)


func _change_stage() -> void:
	_recover()
	if is_riding:
		_stand_up()
		_roar_seconds = RISING_SECONDS
		roared.emit()
	else:
		super()


func _stand_up() -> void:
	var seated := _king.global_transform
	_king.reparent(self)
	_leave_throne()
	_body = _king
	body_radius = ON_FOOT_RADIUS
	var shape: CylinderShape3D = $Shape.shape.duplicate()
	shape.radius = ON_FOOT_RADIUS
	$Shape.shape = shape
	move_and_collide(Ground.to_world(facing * STEP_AHEAD))
	_king.global_transform = seated
	_king.rest_in(CharacterModel.IDLE)
	perform(RISE)
	var straight := Transform3D(Basis(Vector3.UP, -facing.angle()), Vector3.ZERO)
	create_tween().tween_property(_king, "transform", straight, RISING_SECONDS)
	stood_up.emit()


## It falls over and turns to dust. Nobody bumps into it.
func _leave_throne() -> void:
	var place := _throne.global_transform
	_throne.menace = 0.0
	remove_child(_throne)
	var remains := FallenThrone.create(_throne, light_color, THRONE_LIES_SECONDS)
	add_sibling(remains)
	remains.global_transform = place
	throne_fell.emit()


## The seat is a bone of the throne. There he has to stay whatever it does.
static func seat(king: Node3D, throne: Node3D) -> void:
	var skeleton: Skeleton3D = throne.find_children("*", "Skeleton3D", true, false)[0]
	var place := BoneAttachment3D.new()
	place.bone_name = SEAT
	skeleton.add_child(place)
	var skeleton_place := _place_within(throne, skeleton)
	var rest := skeleton.get_bone_global_rest(skeleton.find_bone(SEAT))
	king.reparent(place, false)
	king.transform = (skeleton_place * rest).affine_inverse() * Transform3D(Basis.IDENTITY, SEATED)


static func _place_within(ancestor: Node3D, node: Node3D) -> Transform3D:
	var place := Transform3D.IDENTITY
	while node != ancestor:
		place = node.transform * place
		node = node.get_parent_node_3d()
	return place


func _threaten(share: float) -> void:
	super(share)
	_king.menace = _body.menace


func _calm_down() -> void:
	super()
	_king.menace = 0.0
