class_name SoundLibrary
extends Resource
## Every sound of the game.

@export var entries: Array[SoundEntry] = []


func find(id: StringName) -> SoundEntry:
	return entries[entries.find_custom(func(entry: SoundEntry) -> bool: return entry.id == id)]
