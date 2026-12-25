class_name EmberHeartEffect
extends BoonEffect
## The heart of a burning enemy bursts: a crown of flames opens to the edge of the blast.

const SECONDS := 0.95
## Share of the reach, how many flames, how tall, and when.
const RINGS := [[0.12, 3, 0.0], [0.5, 7, 0.05], [0.86, 13, 0.11]]
const FLAME_HEIGHT := 1.7
const FLAME_SECONDS := 0.55

var _reach: float


func _init(reach: float) -> void:
	_reach = reach


func _ready() -> void:
	var gold := COLORS[Boon.Element.FIRE]
	add_child(LightFlames.create(_spots(), FLAME_HEIGHT, FLAME_SECONDS))
	var blast := BlastEffect.create(_reach, gold)
	blast.position.y = SpellEffect.FLOOR_HEIGHT
	add_child(blast)
	_add_star(gold, 4.0, Vector3.UP * 0.8, 0.3)
	_glow_on_floor()
	add_child(LightDust.create_around(_reach, gold))
	_flash_light(gold, _reach * 2.0)
	_end_after(SECONDS)


func _spots() -> Array[Vector3]:
	var spots: Array[Vector3] = []
	for ring: Array in RINGS:
		var count: int = ring[1]
		for i in count:
			var place := Vector2.from_angle(TAU * (i + randf() * 0.5) / count) * _reach * float(ring[0])
			spots.append(Vector3(place.x, place.y, ring[2]))
	return spots


func _glow_on_floor() -> void:
	var burst := BurstBeam.new(_reach, 0)
	var material := floor_material(BeamMesh.size_of(burst), Boon.Element.FIRE)
	material.set_shader_parameter("softness", Vector2(0.001, _reach * 0.35))
	_add_mesh(BeamMesh.build(burst, Vector2.RIGHT, 1.0), material, SpellEffect.FLOOR_HEIGHT)
	SpecialEffect.tween_parameter(create_tween(), material, &"fade", 0.0, 1.0, SECONDS)
