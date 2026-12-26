@abstract
class_name BossFarewell
extends Node3D
## What happens where a boss fell: a light rises that still speaks with its voice, and then it goes where it belongs.

## It hovers now and waits until the last word is said.
signal risen
signal over
signal heard(sound: StringName)

## The camera follows it, and the words appear over it.
var focus: Node3D
## How high above it.
var voice_height := 0.7


## Everything after the last word.
@abstract func fly() -> void


## Whatever it is doing is done at once.
@abstract func advance() -> void


## Skipped or not, it looks afterwards as if all of it had happened.
@abstract func leave() -> void
