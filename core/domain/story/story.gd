class_name Story
extends RefCounted
## The scenes that are told in full only the first time, each named after its talk.
## The opening is not one of them: every run begins with it.

## Was played to its end or skipped.
const PROLOGUE := &"prologue"
## The key of the first spell in the player's life was shown.
const SPELL_KEY_SHOWN := &"spell_key_shown"
## Told whenever the prologue is played.
const GRAVEDIGGER_RISES := &"gravedigger_meeting"
const GRAVEDIGGER_FALLS := &"gravedigger_farewell"
const GOLEM_RISES := &"ember_golem_meeting"
const GOLEM_FALLS := &"ember_golem_farewell"
const COMMANDER_RISES := &"dawnless_commander_meeting"
const COMMANDER_FALLS := &"dawnless_commander_farewell"
const SAGE_RISES := &"shadow_sage_meeting"
const SAGE_FALLS := &"shadow_sage_farewell"
const KING_RISES := &"crowned_king_meeting"
const KING_FALLS := &"crowned_king_farewell"
const SCENES: Array[StringName] = [
	GOLEM_RISES, GOLEM_FALLS, COMMANDER_RISES, COMMANDER_FALLS, SAGE_RISES, SAGE_FALLS,
	KING_RISES, KING_FALLS]
## One in every chapter of the whole story.
const SUN_PIECES := 4
