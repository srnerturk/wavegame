class_name ChapterTale
extends Resource
## The three scenes of a chapter: how it begins, how its boss enters, what its fall brings.

## The ids are those of Story.
@export var opening_id: StringName
@export var opening: StoryReel
@export var entrance_id: StringName
## A BossEntrance.
@export var entrance: PackedScene
@export var ending_id: StringName
## Told after the shard has gone into the sword.
@export var ending: StoryReel
