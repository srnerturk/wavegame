---
name: blender-art
description: Build or change this game's models, animations and card pictures with its Blender Python scripts. Use before touching art/ or adding anything to content/models or content/icons.
---

# Models and pictures

Everything is built by scripts, never by hand: change the script and rebuild. Do not edit `.glb` files.

```
art/build.sh characters/orc.py                      # one script; without arguments all of them
blender -b --factory-startup -P art/items/icons.py -- ice_wave   # only these cards
blender --background --python art/preview.py -- OUT.png MODEL HELD VIEW CLIP:SECONDS ...
```

Blender is `/Applications/Blender.app/Contents/MacOS/Blender`. Write previews to `$TMPDIR` and look at them
with Read; the head comment of `preview.py` explains its arguments (views `front side back game`).

## Kit

- `kit.py`: `start`, parts (`lathe ball box tube ring sheet plate blade mesh`), `on(bone)`, `finish(path, rig)`.
  Colours come only from `PALETTE`, each with a surface: `matte`, `metal` or `glow`.
- `biped.py` skeleton and shared clips, `masonry.py` stone, `studio.py` light for pictures.
- Rooms: `Stones` for walls and `Slabs` for floors, worn and chipped, with `mortar` behind them, never black gaps.
  A hollow wall needs a mortar core, or light leaks through chipped corners. `start(has_stone=True)` gives stone colours the
  game's stone shader; only for things that stand still, because its stains hang in the world.
- `dungeon/ramparts.py -- yard` builds one plan; all three in a row take minutes, side by side one.
- Models face -Y while built, +X once exported ("ahead" in the game). Clips run at 60 fps.
- Clips the game expects: `idle`, `run` (loops), `attack`, `hurt`; the knight also has `dash` and
  three blows for every weapon, `<sword id>_1` to `_3`. Bones `hand.L` and `hand.R` carry things.

## The knight's blows (`sword_play.py`)

- Each blow is a few `Stance` keys (frame, pose); `flow` runs through them without stopping.
- The rules strike when the button is pressed: the blade crosses the front within 4 frames, never a wind-up first.
- The way back is the wind-up of the next blow. `record` adds the next first stance at the weapon's pace, which is
  60 / `swings_per_second`: change both together. `test_character_models.gd` checks the joints.
- Cape, tabard and plume bones swing by themselves in the game (`LooseParts`, a `SpringBoneSimulator3D`); clips only
  give them a direction. `BodySway` leans and turns the whole body, so clips need no lean for starting or stopping.
- The whip is a grip plus a chain: `ChainPhysics` moves it, `ChainLash` draws `chain_link` and `chain_barb`. The beam
  still decides who is hit. `whip.glb` is the whole whip, lying still: pictures, menu, sword choice.
- In the game `is_fluid` bodies blend out of any pose (`PoseCarry`) and use the clip's legs only while standing.

## Look

- Medieval, dark gothic, big heads and hands, readable silhouette from the isometric camera.
  Detailed, but not busy. The knight's visor is closed.
- An enemy's trait must show in its shape, not only in its colour.
- Obstacles fill exactly the space that their collision shape blocks.
- Pictures: one function per card, named after the id, in `icons.py` and in its list at the end with a halo
  (`COLD`, `WARM`, `VIOLET`). `sunlight` and `candle` read as pale fire; `light` is cyan, `wax` turns grey.

After building: `tools/test.sh import`, then `character_models`, `enemy_bodies`, `dungeon` or `item_card`.
