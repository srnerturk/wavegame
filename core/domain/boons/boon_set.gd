class_name BoonSet
extends RefCounted
## The boons of one run. Every move carries one at most.

var boons: Array[Boon]:
	get:
		return _boons

var _boons: Array[Boon] = []


func add(boon: Boon) -> void:
	_boons.append(boon)


func has(id: StringName) -> bool:
	return _boons.any(func(boon: Boon) -> bool: return boon.id == id)


## Null while nothing sits on this move.
func on(move: Boon.Move) -> Boon:
	for boon in _boons:
		if boon.move == move and not boon.is_rare:
			return boon
	return null


## Two of an element make each other stronger.
func is_paired(element: Boon.Element) -> bool:
	return _boons.filter(func(boon: Boon) -> bool:
		return not boon.is_rare and boon.element == element).size() >= 2


## What the blows of this swing carry. Null for ordinary ones, and for echoes.
func behind(swing: Swing) -> Boon:
	match swing.kind:
		Swing.Kind.SLASH:
			return on(Boon.Move.FINISHER) if swing.is_finisher else null
		Swing.Kind.DASH:
			return on(Boon.Move.DASH)
		Swing.Kind.THROWN, Swing.Kind.LANDING, Swing.Kind.PULL, Swing.Kind.SCATTERED:
			return on(Boon.Move.THROW)
		Swing.Kind.SPECIAL:
			return on(Boon.Move.SPECIAL)
	return null
