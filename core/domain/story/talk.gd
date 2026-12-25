class_name Talk
extends RefCounted
## A few sentences between characters, in the order they are said.

const KNIGHT := &"knight"
const CANDLE_MAKER := &"candle_maker"


class Line:
	extends RefCounted

	var speaker: StringName
	## A key in the texts.
	var text: String
	## The key of the name over the sentence.
	var speaker_name: String:
		get:
			return "SPEAKER_%s" % String(speaker).to_upper()

	func _init(p_speaker: StringName, p_text: String) -> void:
		speaker = p_speaker
		text = p_text


var id: StringName
var lines: Array[Line] = []
## Told once. Everything else may be said again and again.
var is_story := true


## The texts are found by the id and the number of the sentence.
func _init(p_id: StringName, speakers: Array[StringName]) -> void:
	id = p_id
	for i in speakers.size():
		lines.append(Line.new(speakers[i], "TALK_%s_%d" % [String(id).to_upper(), i + 1]))


func as_small_talk() -> Talk:
	is_story = false
	return self
