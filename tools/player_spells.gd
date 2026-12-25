extends RefCounted
## Everything the bots know about spells, in one place and only by name. When the game loses its spells, delete
## this file and the lines of player_bot.gd that say "_spells".

## Plays as if there were none: it learns nothing and casts nothing.
var is_off := OS.get_environment("SPELLS") == "off"

var _run: Run


func _init(run: Run) -> void:
	_run = run


func is_choosing() -> bool:
	return RunSession.State.keys()[_run._session.state] == "LEARNING"


func learn(chance: RandomNumberGenerator) -> void:
	var screen: Node = _run.get("_spell_screen")
	if is_off:
		screen.hide()
		_run._session._advance()
		_run._show_next_step()
		return
	screen._cards.get_child(chance.randi_range(0, screen._cards.get_child_count() - 1)).pressed.emit()


func is_ready() -> bool:
	return not is_off and _run._session.get("spells").is_ready
