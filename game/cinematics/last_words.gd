class_name LastWords
extends BossFarewell
## Who gave up speaks from where he sits. There is no light to rise and nothing to give.

const CATCHES_BREATH_SECONDS := 0.5
const SITTING_HEIGHT := 1.9


static func create(boss: Boss) -> LastWords:
	var scene := LastWords.new()
	scene.focus = boss
	scene.voice_height = SITTING_HEIGHT
	return scene


func _ready() -> void:
	create_tween().tween_callback(risen.emit).set_delay(CATCHES_BREATH_SECONDS)


func fly() -> void:
	over.emit()


## There is nothing to hurry but the words.
func advance() -> void:
	pass


func leave() -> void:
	queue_free()
