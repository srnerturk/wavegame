class_name LoadingHand
extends Node
## The left hand while the pistol is loaded: first it pours light in, then it rams it home.

const FLASK := preload("res://content/models/swords/antique_pistol_flask.glb")
const ROD := preload("res://content/models/swords/antique_pistol_rod.glb")
## The clip is made for loading in this time.
const MADE_FOR_SECONDS := 1.4
## When it takes each of them up, and when it lets go.
const FLASK_SECONDS := Vector2(0.2, 0.55)
const ROD_SECONDS := Vector2(0.62, 1.0)

var _body: CharacterModel
var _work: Tween


static func create(body: CharacterModel) -> LoadingHand:
	var hand := LoadingHand.new()
	hand._body = body
	return hand


## In less time everything goes faster.
func begin(seconds: float) -> void:
	stop()
	_work = create_tween().set_parallel()
	_work.set_speed_scale(MADE_FOR_SECONDS / seconds)
	_use(FLASK, FLASK_SECONDS)
	_use(ROD, ROD_SECONDS)


## Something else needs the hand.
func stop() -> void:
	if _work and _work.is_valid():
		_work.kill()
		_put_away()


func _use(tool: PackedScene, seconds: Vector2) -> void:
	_work.tween_callback(func() -> void: _body.hold(tool, CharacterModel.LEFT_HAND)).set_delay(seconds.x)
	_work.tween_callback(_put_away).set_delay(seconds.y)


func _put_away() -> void:
	_body.drop(CharacterModel.LEFT_HAND)
