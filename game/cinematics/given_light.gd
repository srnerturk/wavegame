class_name GivenLight
extends BossFarewell
## The end of the whole story. The king speaks once more out of his crown. Then the knight gives its light: three
## pieces of the sun leave the sword, the fourth leaves its chest, above the terrace they become one, and it is morning.

const MORNING := preload("res://content/chapters/palace_morning.tres")
const SEA := preload("res://game/rooms/mist_sea.gdshader")
const MORNING_SEA: Dictionary[StringName, Variant] = {
	&"crest": Color(1.0, 0.86, 0.74), &"trough": Color(0.82, 0.58, 0.6),
	&"dawn": Color(1.0, 0.84, 0.56), &"dawn_share": 1.0, &"awake": 1.0,
}
const MORNING_STONE: Dictionary[StringName, Variant] = {&"haze": Color(0.95, 0.75, 0.66)}
const CHIMES := &"sun_shard"
const CRACKING := &"helmet_cracks"
const JOINING := &"light_bursts"
const CROWN_SECONDS := 1.3
const TURN_SECONDS := 1.0
const GATHER_SECONDS := 2.0
const GIVE_SECONDS := 1.8
const RISE_SECONDS := 2.4
const MORNING_SECONDS := 3.4
const REST_SECONDS := 1.4
const STEPS := 6
## From the last word to the first picture.
const FLIGHT_SECONDS := (
	TURN_SECONDS + GATHER_SECONDS + GIVE_SECONDS + RISE_SECONDS + MORNING_SECONDS + REST_SECONDS)
const VEIL_SECONDS := 0.6
const LEAVE_SECONDS := 0.6

const CROWN_HEIGHT := 1.1
const CROWN_ENERGY := 2.2
const CHEST_HEIGHT := 1.05
const LOOK_HEIGHT := 1.0
## The pieces circle the knight here before they rise.
const RING_RADIUS := 1.5
const RING_HEIGHT := 1.9
const TURNS_PER_SECOND := 0.22
const FASTEST_TURNS := 1.3
const SPINS_PER_SECOND := 0.6
const SUN_HEIGHT := 5.4
const SUN_ENERGY := 4.0
const CHEST_ENERGY := 5.0
## How far the camera looks up after them.
const LOOK_UP := 2.4
const DUST_RADIUS := 0.9
const DUST_INTERVAL := 0.2

var _player: Player
var _room: Room
var _special_stage: SpecialStage
var _tween: Tween
var _steps: Array[Callable] = []
## How far each piece has come from where it was to its place in the ring, from 0 to 1.
var _shares: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _angle := 0.0
var _turns := TURNS_PER_SECOND
var _ring_radius := RING_RADIUS
var _ring_height := RING_HEIGHT
var _seconds_until_dust := 0.0
var _morning := 0.0
## How whatever lies around the terrace looked at night, by its material.
var _nights: Dictionary[ShaderMaterial, Dictionary] = {}

@onready var _focus: Marker3D = $Focus
@onready var _crown_light: OmniLight3D = $Focus/CrownLight
@onready var _crown_glow: MeshInstance3D = $Focus/CrownLight/Glow
@onready var _pieces: Array[MeshInstance3D] = [$Pieces/Piece1, $Pieces/Piece2, $Pieces/Piece3, $Pieces/Piece4]
@onready var _chest_light: OmniLight3D = $ChestLight
@onready var _sun: MeshInstance3D = %Sun
@onready var _sun_light: OmniLight3D = $Sun/Light
@onready var _veil: ColorRect = %Veil


## Call it before the scene enters the tree.
func prepare(player: Player, room: Room, special_stage: SpecialStage) -> void:
	_player = player
	_room = room
	_special_stage = special_stage


func _ready() -> void:
	focus = _focus
	_steps = [_turn_to_knight, _gather, _give, _rise, _dawn, _rest]
	_borrow_view()
	heard.emit(CHIMES)
	_crown_glow.scale = Vector3.ONE * 0.01
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	_tween.tween_property(_focus, "position:y", CROWN_HEIGHT, CROWN_SECONDS)
	_tween.tween_property(_crown_glow, "scale", Vector3.ONE, CROWN_SECONDS)
	_tween.tween_property(_crown_light, "light_energy", CROWN_ENERGY, CROWN_SECONDS)
	_tween.chain().tween_callback(risen.emit)


func fly() -> void:
	_special_stage.dim()
	_take_step()


func advance() -> void:
	_tween.custom_step(FLIGHT_SECONDS)


func leave() -> void:
	_tween.kill()
	_special_stage.restore()
	_player.is_overflowing = false
	for part: Node3D in [_focus, _chest_light, _sun, $Pieces]:
		part.hide()
	_veil.hide()
	set_process(false)
	var farewell := create_tween()
	farewell.tween_method(_show_morning, _morning, 1.0, LEAVE_SECONDS)
	farewell.tween_callback(queue_free)


func _process(delta: float) -> void:
	_angle += TAU * _turns * delta
	for i in _pieces.size():
		var from := _chest() if i == Story.SUN_PIECES - 1 else _player.sword_place()
		var ring := Vector3(_ring_radius, 0.0, 0.0).rotated(Vector3.UP, _angle + TAU * i / _pieces.size())
		var goal := _player.global_position + ring + Vector3.UP * _ring_height
		_pieces[i].global_position = from.lerp(goal, _shares[i])
		_pieces[i].rotate_y(TAU * SPINS_PER_SECOND * delta)
		_pieces[i].visible = _shares[i] > 0.0 and not _sun.visible
	_seconds_until_dust -= delta
	if _seconds_until_dust <= 0.0:
		_seconds_until_dust = DUST_INTERVAL
		for piece in _pieces:
			if piece.visible:
				_add(LightDust.create_around(0.3, SpecialEffect.GOLD), piece.global_position)


func _take_step() -> void:
	if _steps.is_empty():
		over.emit()
		return
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	(_steps.pop_front() as Callable).call()
	_tween.chain().tween_callback(_take_step)


## The light of the king goes out, and the camera leaves the crown.
func _turn_to_knight() -> void:
	_tween.tween_property(_crown_glow, "scale", Vector3.ONE * 0.01, TURN_SECONDS)
	_tween.tween_property(_crown_light, "light_energy", 0.0, TURN_SECONDS)
	_tween.tween_property(
		_focus, "global_position", _player.global_position + Vector3.UP * LOOK_HEIGHT, TURN_SECONDS)


## Three pieces leave the sword, one after another.
func _gather() -> void:
	heard.emit(CHIMES)
	var pause := GATHER_SECONDS / Story.SUN_PIECES
	for i in Story.SUN_PIECES - 1:
		_send_piece(i, GATHER_SECONDS - pause * 2.0).set_delay(pause * i)


## The fourth was inside the knight all the time, and the helmet cannot hold it.
func _give() -> void:
	heard.emit(CRACKING)
	_player.is_overflowing = true
	_chest_light.global_position = _chest()
	_add(LightDust.create_around(DUST_RADIUS, SpecialEffect.GOLD), _chest())
	_tween.tween_property(
		_chest_light, "light_energy", CHEST_ENERGY * Preferences.flash_share, GIVE_SECONDS * 0.4)
	_send_piece(Story.SUN_PIECES - 1, GIVE_SECONDS)


func _rise() -> void:
	_tween.tween_property(self, "_turns", FASTEST_TURNS, RISE_SECONDS).set_ease(Tween.EASE_IN)
	_tween.tween_property(self, "_ring_radius", 0.0, RISE_SECONDS).set_ease(Tween.EASE_IN)
	_tween.tween_property(self, "_ring_height", SUN_HEIGHT, RISE_SECONDS)
	_tween.tween_property(_focus, "position:y", _focus.position.y + LOOK_UP, RISE_SECONDS)
	_tween.tween_property(_chest_light, "light_energy", 0.0, RISE_SECONDS)


func _dawn() -> void:
	heard.emit(JOINING)
	_player.is_overflowing = false
	_special_stage.restore()
	_sun.global_position = _player.global_position + Vector3.UP * SUN_HEIGHT
	_sun.show()
	_room.add_child(LightFlood.create(_room.size))
	var material: ShaderMaterial = _sun.material_override
	SpecialEffect.tween_parameter(_tween, material, &"whole", 0.0, 1.0, MORNING_SECONDS * 0.5)
	SpecialEffect.tween_parameter(
		_tween, material, &"blaze", 0.2, lerpf(0.6, 1.0, Preferences.flash_share), MORNING_SECONDS * 0.6)
	_tween.tween_property(_sun_light, "light_energy", SUN_ENERGY, MORNING_SECONDS * 0.4)
	_tween.tween_method(_show_morning, 0.0, 1.0, MORNING_SECONDS)


## Long enough to look at it. Then the picture grows dark for what is told with pictures.
func _rest() -> void:
	_tween.tween_property(_veil, "color:a", 1.0, VEIL_SECONDS).set_delay(REST_SECONDS - VEIL_SECONDS)


func _send_piece(index: int, seconds: float) -> MethodTweener:
	return _tween.tween_method(
		func(share: float) -> void: _shares[index] = share, 0.0, 1.0, seconds).set_ease(Tween.EASE_IN_OUT)


## On the side of the camera, so that it is seen whichever way the knight looks.
func _chest() -> Vector3:
	var towards_camera := get_viewport().get_camera_3d().global_basis.z
	towards_camera.y = 0.0
	return _player.global_position + Vector3.UP * CHEST_HEIGHT + towards_camera.normalized() * Player.BODY_RADIUS


## The next room of this kind lies over the same clouds, and there it is night again.
func _borrow_view() -> void:
	for sheet in _room.awakening.moonlight:
		var material: ShaderMaterial = (sheet.mesh as PlaneMesh).material
		if material.shader == SEA:
			sheet.material_override = material.duplicate()
			_remember_night(sheet.material_override)
	for part: MeshInstance3D in _room.awakening.nave.find_children("*", "MeshInstance3D", true, false):
		for i in part.get_surface_override_material_count():
			var material := part.get_surface_override_material(i) as ShaderMaterial
			if material and material.shader == RoomAwakening.FAR_STONE:
				_remember_night(material)


func _remember_night(material: ShaderMaterial) -> void:
	_nights[material] = {}
	for parameter in _morning_of(material):
		_nights[material][parameter] = material.get_shader_parameter(parameter)


func _morning_of(material: ShaderMaterial) -> Dictionary[StringName, Variant]:
	return MORNING_SEA if material.shader == SEA else MORNING_STONE


func _show_morning(share: float) -> void:
	_morning = share
	_special_stage.turn_sky(MORNING, share)
	for material in _nights:
		var morning := _morning_of(material)
		for parameter in morning:
			material.set_shader_parameter(parameter, lerp(_nights[material][parameter], morning[parameter], share))


func _add(effect: Node3D, place: Vector3) -> void:
	add_child(effect)
	effect.global_position = place
