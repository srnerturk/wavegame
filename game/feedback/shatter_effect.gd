class_name ShatterEffect
extends CPUParticles3D
## Shards of light flying off a slain enemy or a struck shield.

const SHARDS := 12
const SHARD_SIZE := Vector3(0.22, 0.22, 0.22)


static func create(direction: Vector2, color: Color, shards: int = SHARDS) -> ShatterEffect:
	var effect := ShatterEffect.new()
	effect.amount = shards
	effect.direction = Ground.to_world(direction, 0.6)
	effect.mesh = _shard_mesh(color)
	return effect


func _ready() -> void:
	lifetime = 0.5
	one_shot = true
	explosiveness = 1.0
	emission_shape = EMISSION_SHAPE_SPHERE
	emission_sphere_radius = 0.35
	spread = 40.0
	initial_velocity_min = 5.0
	initial_velocity_max = 10.0
	gravity = Vector3(0.0, -12.0, 0.0)
	angular_velocity_min = -360.0
	angular_velocity_max = 360.0
	scale_amount_curve = _shrinking_curve()
	finished.connect(queue_free)
	emitting = true


static func _shard_mesh(color: Color) -> Mesh:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color.lerp(Color.WHITE, 0.3)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.5
	var mesh := PrismMesh.new()
	mesh.size = SHARD_SIZE
	mesh.material = material
	return mesh


static func _shrinking_curve() -> Curve:
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	return curve
