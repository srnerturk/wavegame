@abstract
class_name SettingsStore
extends RefCounted
## Keeps the player's choices between games.


## Null when nothing readable is kept.
@abstract func load_settings() -> Settings


@abstract func save_settings(settings: Settings) -> void
