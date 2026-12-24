class_name SoundEntry
extends Resource
## One sound of the game: its recordings and how they may be played.

@export var id: StringName
@export var recordings: Array[AudioStream] = []
@export var bus := &"Action"
@export var volume_db := 0.0
## Lets one recording serve as another voice.
@export_range(0.5, 2.0) var pitch := 1.0
## How far the pitch may stray to either side, so that repetition does not tire the ear.
@export_range(0.0, 0.2) var pitch_share := 0.0
@export var max_voices := 1
## The shortest time between two starts.
@export var gap_msec := 0
## Decides who stays when there is no room for everyone.
@export var priority := VoiceLimiter.Priority.REST
