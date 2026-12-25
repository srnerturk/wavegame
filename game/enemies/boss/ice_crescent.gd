class_name IceCrescent
extends Arrow
## A blade of ice that flies along the ground until it meets its prey or a wall.

const FLIGHT_SPEED := 11.0
const SHAPE_REACH := 1.5
const SHAPE_DEGREES := 80.0
const FLOAT_HEIGHT := 0.55
## Rimmed like every danger, with ice inside.
const RIM := BlastEffect.DANGER_COLOR


func _ready() -> void:
	super()
	speed = FLIGHT_SPEED
	for layer: Array in [[1.0, RIM, 0.0], [0.82, SpecialEffect.ICE, 0.02]]:
		var blade := MeshInstance3D.new()
		blade.mesh = BeamMesh.build(
			ArcBeam.new(SHAPE_REACH * float(layer[0]), SHAPE_DEGREES, 0), Vector2.RIGHT, 1.0)
		blade.material_override = SpecialEffect.light_material(layer[1])
		blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		blade.position = Vector3(-SHAPE_REACH * 0.6, FLOAT_HEIGHT + float(layer[2]), 0.0)
		add_child(blade)
