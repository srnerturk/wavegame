class_name ChapterTale
extends Resource
## The three scenes of a chapter: how it begins, how its boss enters, what its fall brings.

## The ids are those of Story.
@export var opening: StoryReel
@export var entrance_id: StringName
## A BossEntrance.
@export var entrance: PackedScene
@export var ending_id: StringName
## Takes the place of the shard that flies into the sword. A GivenLight.
@export var finale: PackedScene
## Begins with the finale and lasts through the ending, whose pictures bring no music then.
@export var finale_music: AudioStream
## Told after the shard has gone into the sword. Without it the story goes straight on.
@export var ending: StoryReel
## Who still speaks over the last picture, and where their words point, in shares of the screen.
@export var mouths: Dictionary[StringName, Vector2] = {}
