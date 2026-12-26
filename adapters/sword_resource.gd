class_name SwordResource
extends Resource
## Editable sword values, translated into the domain's Sword.

enum Shape { ARC, LINE, BURST, TWIN, WHIP, BULLET }

@export var id: StringName
@export var swings_per_second := 2.5
## How many blows lead to the finisher, that one included.
@export var series_length := Sword.USUAL_SERIES
## For a weapon whose series is a drum of shots. Zero for all others.
@export var reload_seconds := 0.0

@export_group("Swing")
@export var shape := Shape.ARC
@export var reach := 4.0
## For arcs and whips. For twin blades the angle between them.
@export var arc_degrees := 120.0
## For lines, bullets and twin blades.
@export var width := 1.0
@export var damage := 10

@export_group("Second move")
@export var second_kind := SecondMove.Kind.THROW
@export var second_reach := 8.0
## For a leap, how far it strikes around its landing.
@export var second_width := 2.4
@export var second_damage := 15
@export var second_cooldown_seconds := 2.5

@export_group("Special")
@export var special_shape := Shape.BURST
@export var special_reach := 7.0
## Only for lines.
@export var special_width := 3.0
@export var special_damage := 40
## For light that stands there for a while and holds its bearer still. Real time, not game time.
@export var special_seconds := 0.0

@export_group("Handling")
## How far a blow turns by itself towards the enemy that was meant.
@export var aim_help_degrees := rad_to_deg(AimAssist.MOST_BEND)
## The share of its speed the bearer keeps while it strikes.
@export var slowed_share := Lunge.SLOWED_SHARE
## How far its light pushes whoever it strikes, in metres.
@export var push := 0.5
## How heavily it lands: how long the world stands still, how hard it shakes and how far a body jolts.
@export var weight := 1.0

@export_group("Looks")
## For every blow it knows, in order: 1 goes to the right, -1 to the left. One series follows another.
@export var sweeps: Array[float] = [-1.0, 1.0, -1.0]
## How far each blow rises to the left, in degrees.
@export var slopes: Array[float] = [0.0, 0.0, 0.0]
## Strikes from afar: the bearer takes no step ahead, and no blade leaves light in the air.
@export var shoots := false
## The bearer's clip of its second move is named after it.
@export var second_clip := &"throw"
@export var model: PackedScene
## Carried in the other hand, by those who come in pairs.
@export var second_model: PackedScene
## For a weapon with a life of its own in the hand. Without it the model itself is carried.
@export var living_model: PackedScene


func carried_model() -> PackedScene:
	return living_model if living_model else model


func to_sword() -> Sword:
	return Sword.new(
		_create_beam(shape, reach, width, damage),
		swings_per_second,
		_create_beam(special_shape, special_reach, special_width, special_damage),
		SecondMove.new(second_kind, second_reach, second_width, second_damage, second_cooldown_seconds),
		series_length,
		reload_seconds
	)


func _create_beam(kind: Shape, beam_reach: float, beam_width: float, beam_damage: int) -> Beam:
	match kind:
		Shape.LINE:
			return LineBeam.new(beam_reach, beam_width, beam_damage)
		Shape.BULLET:
			return LineBeam.bullet(beam_reach, beam_width, beam_damage)
		Shape.BURST:
			return BurstBeam.new(beam_reach, beam_damage)
		Shape.TWIN:
			return TwinBeam.new(beam_reach, beam_width, arc_degrees, beam_damage)
		Shape.WHIP:
			return WhipBeam.new(beam_reach, arc_degrees, beam_damage)
		_:
			return ArcBeam.new(beam_reach, arc_degrees, beam_damage)
