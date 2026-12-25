class_name Conversation
extends CanvasLayer
## Shows a talk, one bubble after another. It goes on by itself, or waits for the reader.

signal over

## Over a picture that was there before.
const LAYER := 7
## How long a sentence stays when it goes on by itself.
const LEAST_SECONDS := 1.4
const SECONDS_PER_LETTER := 0.055

var _talk: Talk
var _speakers: Dictionary[StringName, Speaker]
var _waits_for_reader: bool
var _next := 0
var _bubble: SpeechBubble
var _tween: Tween


static func create(
	talk: Talk, speakers: Dictionary[StringName, Speaker], waits_for_reader: bool
) -> Conversation:
	var conversation := Conversation.new()
	conversation._talk = talk
	conversation._speakers = speakers
	conversation._waits_for_reader = waits_for_reader
	conversation.layer = LAYER
	return conversation


func _ready() -> void:
	advance()


## The next sentence, or the end after the last one.
func advance() -> void:
	if _bubble:
		_bubble.queue_free()
		_bubble = null
	if _next == _talk.lines.size():
		over.emit()
		queue_free()
		return
	var line := _talk.lines[_next]
	_next += 1
	_bubble = SpeechBubble.create(line, _speakers[line.speaker])
	add_child(_bubble)
	if _waits_for_reader:
		return
	_tween = create_tween()
	_tween.tween_callback(advance).set_delay(seconds_for(tr(line.text)))


static func seconds_for(text: String) -> float:
	return LEAST_SECONDS + text.length() * SECONDS_PER_LETTER
