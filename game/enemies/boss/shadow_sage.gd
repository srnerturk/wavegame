class_name ShadowSage
extends Boss
## The boss of the library. He splits, he drinks the light of the room, and in the end he fights as the
## shadow of the knight.

## Where his images rise. He has already moved to a place of his own.
signal split(places: Array[Vector3])
## He begins to drink the light of the candles.
signal light_drawn
signal light_burst
signal snuffers_called
signal false_candle_set
## His own shape is gone, and he needs the one of the knight.
signal shape_taken
signal blow_struck(placed: PlacedBeam)

const IDLE := &"idle"
const STUNNED := &"stunned"
const KNEEL := &"kneel"
const KNEEL_SECONDS := 0.6
const KNIGHT := preload("res://content/models/knight.glb")
const SHADOW_SIZE := 1.2
const SHADOW := Color(0.015, 0.02, 0.05, 0.9)
const CHEST_ENERGY := 5.0

## What he has drunk. Null before the first time.
var light: SwallowedLight
## Whose blows he strikes. Null until he is the shadow.
var sword: SwordResource
var is_staggered: bool:
	get:
		return _stagger_seconds > 0.0

var _stagger_seconds := 0.0
var _kneeling_seconds := 0.0

@onready var _own_body := _body
@onready var _swallow: BossAttack = get_node_or_null("Swallow")
@onready var _chest_light: OmniLight3D = $ChestLight


## He was found among his images.
func stagger() -> void:
	_drop_attack()
	_stagger_seconds = Mirage.STAGGER_SECONDS
	rest_in(STUNNED)


## What his body does while nothing else is asked of it.
func rest_in(loop: StringName) -> void:
	_own_body.rest_in(loop)


## Rises again somewhere else. His images keep away from him as from each other.
func rise_at(place: Vector3) -> void:
	add_to_group(Mirage.FAMILY)
	global_position = place
	_emerging_seconds = 0.0
	_body.scale = Vector3.ONE * 0.01


func take_shape(p_sword: SwordResource) -> void:
	sword = p_sword
	var shadow := CharacterModel.new()
	shadow.name = "Shadow"
	shadow.model = KNIGHT
	add_child(shadow)
	shadow.hold(sword.model)
	if sword.second_model:
		shadow.hold(sword.second_model, CharacterModel.LEFT_HAND)
	shadow.stand_out(1.0)
	_own_body.hide()
	_body = shadow
	_size = SHADOW_SIZE
	_clear_tint()
	rise_at(global_position)


func fall() -> void:
	if _body != _own_body:
		_body.queue_free()
		_body = _own_body
		_body.rotation.y = -facing.angle()
		_body.show()
	super()


func _process(_delta: float) -> void:
	_chest_light.light_energy = light.share * CHEST_ENERGY if light else 0.0


func _act(delta: float) -> void:
	if _kneeling_seconds > 0.0:
		_kneeling_seconds -= delta
		if _kneeling_seconds <= 0.0:
			shape_taken.emit()
	elif _stagger_seconds > 0.0:
		_stagger_seconds -= delta
		if _stagger_seconds <= 0.0:
			rest_in(IDLE)
	else:
		super(delta)


func _change_stage() -> void:
	_stagger_seconds = 0.0
	rest_in(IDLE)
	if stage < LAST_STAGE:
		super()
		return
	_kneeling_seconds = KNEEL_SECONDS
	perform(KNEEL)
	roared.emit()


## Nothing is more important to him than the light.
func _pick_attack() -> BossAttack:
	return _swallow if _swallow and _swallow.is_ready() else super()


func _clear_tint() -> void:
	if _body == _own_body:
		super()
	else:
		_set_tint(SHADOW)
