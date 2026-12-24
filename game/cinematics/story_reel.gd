class_name StoryReel
extends Resource
## Pictures that tell a part of the story, one after another.

@export var shots: Array[StoryShot] = []
@export var music: AudioStream


func seconds() -> float:
	return shots.reduce(func(sum: float, shot: StoryShot) -> float: return sum + shot.seconds, 0.0)
