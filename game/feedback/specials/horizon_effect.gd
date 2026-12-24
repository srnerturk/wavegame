class_name HorizonEffect
extends SpecialEffect
## The spear's special: a hair-thin line shows the way, then a spear as long as a room flies along it.

const SPEAR := preload("res://content/models/effects/great_spear.glb")
const HEIGHT := 0.75
const LINE_WIDTH := 0.05
const FLIGHT_SECONDS := 0.3
const VANISH_SECONDS := 0.35
const FIRST_RING := 2.5
const RING_DISTANCE := 3.0
const RING_RADIUS := 1.6
const RINGS := 5

var _line: MeshInstance3D


func _show_windup() -> void:
	var thread := BoxMesh.new()
	thread.size = Vector3(1.0, LINE_WIDTH, LINE_WIDTH)
	_line = _add_mesh(thread, light_material(CYAN))
	_line.scale.x = 0.01
	_line.position.y = HEIGHT
	var tween := _real_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween.tween_property(_line, "scale:x", _beam.reach, WINDUP_SECONDS)
	tween.tween_property(_line, "position:x", _beam.reach / 2.0, WINDUP_SECONDS)


func _show_release() -> void:
	var spear: Node3D = SPEAR.instantiate()
	ToonLook.dress(spear)
	spear.position = Vector3(1.0, HEIGHT, 0.0)
	add_child(spear)
	var light := _add_light(CYAN, 2.2, 2.5)
	var tween := _real_tween()
	tween.tween_property(spear, "position:x", _beam.reach, FLIGHT_SECONDS)
	tween.tween_property(spear, "scale", Vector3(1.0, 0.01, 0.01), VANISH_SECONDS).set_delay(FLIGHT_SECONDS)
	tween.tween_property(light, "position:x", _beam.reach * 0.6, FLIGHT_SECONDS)
	tween.tween_property(light, "light_energy", 0.0, VANISH_SECONDS).set_delay(FLIGHT_SECONDS)
	tween.tween_property(_line, "scale:z", 0.0, SECONDS * 0.8)
	for i in RINGS:
		var distance := FIRST_RING + RING_DISTANCE * i
		tween.tween_callback(_add_ring.bind(distance)).set_delay(FLIGHT_SECONDS * distance / _beam.reach)


## A ring that the spear leaves in the air it has pierced.
func _add_ring(distance: float) -> void:
	var ring := BlastEffect.create(RING_RADIUS, CYAN)
	ring.position = Vector3(distance, HEIGHT, 0.0)
	ring.rotation.z = PI / 2.0
	add_child(ring)

func _light_color() -> Color:
	return CYAN
