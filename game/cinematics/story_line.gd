class_name StoryLine
extends Resource
## One sentence of the story, written and spoken.

## A key in strings.csv.
@export var text: String
## The narrator, by language. Without a recording there is only the writing.
@export var voices: Dictionary[String, AudioStream] = {}
