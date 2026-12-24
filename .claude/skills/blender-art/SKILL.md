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
- Models face -Y while built, +X once exported ("ahead" in the game). Clips run at 60 fps.
- Clips the game expects: `idle`, `run` (loops), `attack`, `hurt`; the knight also has `slash_left`,
  `slash_right`, `finisher`, `dash`. Bones `hand.L` and `hand.R` carry things.

## Look

- Medieval, dark gothic, big heads and hands, readable silhouette from the isometric camera.
  Detailed, but not busy. The knight's visor is closed.
- An enemy's trait must show in its shape, not only in its colour.
- Obstacles fill exactly the space that their collision shape blocks.
- Pictures: one function per card, named after the id, in `icons.py` and in its list at the end with a halo
  (`COLD`, `WARM`, `VIOLET`). `sunlight` and `candle` read as pale fire; `light` is cyan, `wax` turns grey.

After building: `tools/test.sh import`, then `character_models`, `enemy_bodies`, `dungeon` or `item_card`.
