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
| White with gold (`BeamEffect.CRITICAL_*`) | a critical blow, at any combo |
| Ice blue (`SpellEffect.ICE`) | frost |
| Pale yellow, dull wine | candles, cloth |

## Picture quality: soft and smooth, never blurred

Every chapter starts from the same picture. Change it in these shared places, never in a model.

| What | Where | Rule |
|---|---|---|
| Edges | `project.godot` | MSAA 4x. No TAA and no FXAA: they blur |
| Light on bodies and stone | `characters/toon.gdshader` | two wide steps that melt into each other |
| Stone | `rooms/stone.gdshader` | stains and grain from the place in the world, no textures |
| Firelight | `rooms/golden_fire.tscn` on a `fire_basket` | four in a room, two with shadows, at the walls and outside every trap (`test_firelight.gd`); golden, never orange |
| Feet | `characters/contact_shadow.tres` | one shade for every body |
| Sun and shadows | `rooms/sun.tscn`, used by the run | blur 2, full opacity, no angular size: a wide sun washed small shadows away and made them grainy |
| Corners, glow, colours | `rooms/*_environment.tres`, one per chapter | ambient occlusion, faint glow, a grading strip: cool shadows, nearly neutral lights; height fog hides the depth below the walls. Cold ambient light against warm fires. Snow needs saturation below 1 |

A new chapter gets its own environment with all of these; `test_picture_quality.gd` checks it.

## Rooms light up as they are won

Every shell (`game/rooms/*_shell.tscn`) needs `Haze` (`PartingMist`, two sheets: more cost too much), `Awakening`
(`RoomAwakening`, at least six `VotiveCandles`, the fires) and a far model outside. `test_awakening.gd` checks every room.
- The light of the slain is a `SoulLight`, a child of the room, so that it leaves with it. `LightFlood` fills a won room.
- `PartingMist`: `follow_blow` for a beam, `part` for a blast, `burst` for a critical blow. Eight clearings at once.
- `ReliefMap.publish` sets the global `room_size`. A room holds at most 110,000 triangles; a frame at most 13 ms in 5K.
- `toon.gdshader` instance uniforms: `flash`, `gilded`, `presence` (the knight), `skin_tone` and `steel_tone` (a crowd).

## Building blocks (`game/feedback`)

- Warnings on the floor: `DangerMark` (circle, square, lane; `progress` 0 to 1). Lanes have no frame, only
  embers streaming the way of the blow.
- Numbers: `HitNumbers` (at most 12 blows at once, points always) throws `LeapingNumber`s. `AimArc` is the faint arc before the knight.
- Light: `BlastEffect` ring, `LightDust` motes, `SparkEffect`, `ShatterEffect` shards, `RemainsEffect` for
  the dead, `GroundScar`, `ScreenRipple`.
- `specials/` the three special attacks, `spells/` ice and flame, `IceCrystals` for anything icy.
- Helpers: `SpecialEffect.shader_material`, `light_material`, `tween_parameter`; `noise.gdshaderinc`.
- Bodies: `CharacterModel` (`play`, `flash`, `hold_still`), dressed by `ToonLook`.
- Effects decide nothing, have no collision, free themselves, and keep to 8 beam lights at once.
- `TIME`, `UV` and other built-ins exist only in `fragment()`; pass them to helper functions.

## Screens and texts

- Look: church craft. Dark iron and old gold from `art/items/ironwork.py`; ornament only in frames, the middle stays empty.
- Theme `game/hud/gothic_theme.tres`: `Title` and `CardName` are gothic; everything else uses `content/fonts/body*.tres`.
  `Number`, `Key` (key cap), `Tablet` (notice). `ForgedBox` stretches a picture that is twice as sharp as it is shown.
- Screens share `CanvasLayer > Dim (backdrop.tscn), Center > Column > Title, Ornament, Cards`. `Backdrop` fades them;
  titles use `GildedLabel`, buttons `ForgedButton`, cards `ItemCard` with a glass from `ItemCard.HUES`.
- Fight: `RouteRow`, `ComboRose`, `ForgedSeal` (dash, special, spell), `BossBar`, `CountLabel`. No control hints there.
- The resolution setting scales only the 3D world (`PicturePlan`, FSR); texts keep the sharpness of the window.
- Main menu: one drawn picture, brought to life by `title_picture.gdshader`. Its sword and sun places are uniforms: change them with the picture.
- They must fit 1920x1080 (`test_screens.gd`, `test_item_card.gd`).
- Every text is a key in `content/text/strings.csv`, Turkish and English.

## Checking without a window

The owner can take real pictures: hand over `! tools/look.sh COMMIT`. It opens the game twice, and leaves
the same scenes (fight, blow, critical blow, half lit, lit, won, boss) of that commit and of now in `.godot/look/before` and `now`, with frame times ("only
drawn" is not limited by the screen). Join the pairs with Blender's Python and look at close-ups, not only at the whole picture.

For a single shader: headless Godot draws nothing. Port the fragment shader to numpy, draw a few moments side by side with
Blender's Python (it has numpy), save a PNG in `$TMPDIR` and look at it with Read. This has caught square
cut-offs, blotches and sign-like arrows. Keep the port out of the repository, and tell the owner that motion was not seen.
