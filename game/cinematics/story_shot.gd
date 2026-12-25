class_name StoryShot
extends Resource
## One picture of the story and what is written and heard with it.

@export var picture: Texture2D
## A key in strings.csv.
@export var text: String
## How long the picture speaks for itself first.
@export var line_delay := 0.0
@export var sound: AudioStream
@export var seconds := 4.0
## Short for a blow, long for a dream.
@export var fade_seconds := 0.7
## The camera drifts from one size to the other, towards the focus.
@export var zoom_from := 1.0
@export var zoom_to := 1.1
## A place in the picture, from its top left corner to its bottom right one.
@export var focus := Vector2(0.5, 0.5)
