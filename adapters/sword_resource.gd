class_name SwordResource
extends Resource
## Editable sword values, translated into the domain's Sword.

enum Shape { ARC, LINE, BURST }

@export var id: StringName
@export var swings_per_second := 2.5

@export_group("Swing")
@export var shape := Shape.ARC
@export var reach := 4.0
## Only for arcs.
@export var arc_degrees := 120.0
## Only for lines.
@export var width := 1.0
@export var damage := 10

@export_group("Special")
@export var special_shape := Shape.BURST
@export var special_reach := 7.0
## Only for lines.
@export var special_width := 3.0
@export var special_damage := 40

@export_group("Looks")
@export var model: PackedScene
@export var blade_size := Vector3(1.3, 0.08, 0.18)


func to_sword() -> Sword:
	return Sword.new(
		_create_beam(shape, reach, width, damage),
		swings_per_second,
		_create_beam(special_shape, special_reach, special_width, special_damage)
	)


func _create_beam(kind: Shape, beam_reach: float, beam_width: float, beam_damage: int) -> Beam:
	match kind:
		Shape.LINE:
			return LineBeam.new(beam_reach, beam_width, beam_damage)
		Shape.BURST:
			return BurstBeam.new(beam_reach, beam_damage)
		_:
			return ArcBeam.new(beam_reach, arc_degrees, beam_damage)
