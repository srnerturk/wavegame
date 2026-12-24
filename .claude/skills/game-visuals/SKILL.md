---
name: game-visuals
description: Visual language, effects, shaders, warnings, HUD, screens and texts of this game, and how to check a picture without a window. Use before changing anything in game/feedback, game/hud, game/shop screens or strings.csv.
---

# Visuals

Dark gothic dungeon, cartoon proportions, Final Fantasy-like feast on every blow. The owner dislikes
anything raw or simple: plain circles, framed boxes, flat bars, traffic-sign arrows.

## Colour is meaning

| Colour | Only for |
|---|---|
| Red, orange | what hurts the player |
| Pale gold (`SpecialEffect.GOLD`), rose | specials and the player's own fire |
| Cyan → blue → violet → white with gold | the beam, by combo tier (`BeamEffect`) |
| Ice blue (`SpellEffect.ICE`) | frost |
| Pale yellow, dull wine | candles, cloth |

## Building blocks (`game/feedback`)

- Warnings on the floor: `DangerMark` (circle, square, lane; `progress` 0 to 1). Lanes have no frame, only
  embers streaming the way of the blow.
- Light: `BlastEffect` ring, `LightDust` motes, `SparkEffect`, `ShatterEffect` shards, `RemainsEffect` for
  the dead, `GroundScar`, `ScreenRipple`.
- `specials/` the three special attacks, `spells/` ice and flame, `IceCrystals` for anything icy.
- Helpers: `SpecialEffect.shader_material`, `light_material`, `tween_parameter`; `noise.gdshaderinc`.
- Bodies: `CharacterModel` (`play`, `flash`, `hold_still`), dressed by `ToonLook`.
- Effects decide nothing, have no collision, free themselves, and keep to 8 beam lights at once.
- `TIME`, `UV` and other built-ins exist only in `fragment()`; pass them to helper functions.

## Screens and texts

- Theme `game/hud/gothic_theme.tres`, variations `Title`, `CardName`, `Card`. Screens share the shape
  `CanvasLayer > Dim, Center > Column > Title, Ornament, Cards`; cards are `ItemCard`.
- They must fit 1920x1080 (`test_screens.gd`, `test_item_card.gd`).
- Every text is a key in `content/text/strings.csv` (Turkish only today; English is planned).

## Checking without a window

Headless Godot draws nothing. Port the fragment shader to numpy, draw a few moments side by side with
Blender's Python (it has numpy), save a PNG in `$TMPDIR` and look at it with Read. This has caught square
cut-offs, blotches and sign-like arrows. Keep the port out of the repository, and tell the owner that motion was not seen.
