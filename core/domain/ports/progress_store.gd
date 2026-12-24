@abstract
class_name ProgressStore
extends RefCounted
## Keeps the player's progress between runs.


## Never fails: without anything kept, it is the progress of a new player.
@abstract func load_progress() -> Progress


@abstract func save_progress(progress: Progress) -> void
