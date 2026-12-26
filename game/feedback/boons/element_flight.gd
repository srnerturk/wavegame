class_name ElementFlight
extends BoonEffect
## Rides on a thrown light, which flies towards its own x, and is gone together with it.

const USUAL_WIDTH := 1.4
const FLAME_HEIGHT := 1.1
const FLAME_SECONDS := 0.4
const FLAMES := 7
const BOLT_SECONDS := 0.3
const TAIL_SECONDS := 0.45
const TAIL_MOTES := 22
## Frost breaks off in splinters.
const SPLINTER_SIZE := Vector3(0.07, 0.3, 0.07)

var _element: Boon.Element
var _width: float


func _init(element: Boon.Element, width: float) -> void:
	_element = element
	_width = width


func _ready() -> void:
	match _element:
		Boon.Element.FIRE:
			add_child(LightFlames.create(_behind_the_front(), FLAME_HEIGHT, FLAME_SECONDS).endless())
			_trail(LightDust.mote_mesh(), Vector3.UP * 1.6)
		Boon.Element.ICE:
			_trail(_splinter(), Vector3.DOWN * 2.5)
		Boon.Element.SPARK:
			_crackle()
			_trail(LightDust.mote_mesh(), Vector3.ZERO)


func _behind_the_front() -> Array[Vector3]:
	var spots: Array[Vector3] = []
	for i in FLAMES:
		var aside := lerpf(-0.45, 0.45, (i + 0.5) / FLAMES)
		spots.append(Vector3(-_width * (0.1 + 1.2 * aside * aside), _width * aside, randf() * FLAME_SECONDS))
	return spots


func _trail(mote: Mesh, pull: Vector3) -> void:
	var tail := CPUParticles3D.new()
	tail.mesh = mote
	tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tail.local_coords = false
	tail.amount = TAIL_MOTES
	tail.lifetime = TAIL_SECONDS
	tail.color = COLORS[_element]
	tail.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	tail.emission_box_extents = Vector3(_width * 0.15, 0.1, _width * 0.4)
	tail.position.x = -_width * 0.35
	tail.spread = 180.0
	tail.gravity = pull
	tail.angle_max = 360.0
	tail.initial_velocity_max = 0.9
	tail.scale_amount_min = 0.6
	tail.scale_amount_max = 1.6
	tail.scale_amount_curve = ShatterEffect.shrinking_curve()
	add_child(tail)
	tail.emitting = true


func _splinter() -> PrismMesh:
	var splinter := PrismMesh.new()
	splinter.size = SPLINTER_SIZE
	splinter.material = SpecialEffect.light_material(COLORS[_element])
	return splinter


## Lightning from one horn of the light to the other, ever anew.
func _crackle() -> void:
	var plane := GroundPlane.new()
	plane.cover(Vector2(_width * 1.1, _width))
	var material := arcs_material(plane.size, 2, BOLT_SECONDS)
	material.set_shader_parameter("rush", 0.1)
	var sheet := _add_mesh(plane, material, 0.05)
	sheet.rotation.y = PI / 2.0
	sheet.position.x = -_width * 0.4
	var tween := create_tween().set_loops()
	SpecialEffect.tween_parameter(tween, material, &"seconds", 0.0, BOLT_SECONDS, BOLT_SECONDS)
	tween.tween_callback(func() -> void: material.set_shader_parameter("seed", randf()))
