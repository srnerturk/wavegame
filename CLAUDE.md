# Işık Kılıcı

Godot 4.6 dungeon roguelike in typed GDScript: isometric, light-beam swords, ~10 minute runs, PC.
The owner plays and decides; answer in Turkish, in plain full sentences, outcome first.

## Where things are

| Path | What | May depend on |
|---|---|---|
| `core/domain` | rules: beams, items, spells, enemies, combo, shop, route | nothing |
| `core/application` | `RunSession` (one run), `ArenaSession` (one fight), `StrikeReport`, `SpellCast` | domain |
| `adapters` | walls, chance, sword resources, `Ground` (2D rules ↔ 3D world) | core |
| `game` | scenes, enemies, effects, HUD, sound; `game/run/run.gd` wires it all | everything |
| `content` | swords, models, icons, sounds, `text/strings.csv` | |
| `art` | Blender scripts that build `content/models` and `content/icons` | |
| `tests` | GUT: `unit` for core, `integration` for scenes, `support` for fakes | |
| `tools` | headless test and bot runners | |
| `docs/superpowers` | `specs/` the design, `plans/` one plan per phase with ticks | |

Rules decide, `game` only shows: input → `RunSession` → report → effects, HUD, sound.
`core` never touches `Node`, `Input`, files or `randf()`.

## Commands

```
tools/test.sh shop screens    # test files by name, without "test_"
tools/test.sh all             # once, at the end of a task
tools/bot.sh normal:1:0       # a bot plays a whole run in seconds; see the file for modes
art/build.sh items/icons.py   # rebuild models or pictures
```

## Load a skill before working on

| Work | Skill |
|---|---|
| running or writing tests, measuring balance, odd Godot failures | `godot-testing` |
| items, enemies, spells, rooms, prices, combo | `game-rules` |
| effects, shaders, warnings, HUD, screens, texts | `game-visuals` |
| models, animations, icons | `blender-art` |
| sounds, music | `game-sounds` |

## How we work

1. Written plan per phase → owner approves → test-first code → owner plays → feedback.
2. Tick the plan while working; when a number changes, change the design document too.
3. Say plainly what was not seen or heard: there is no window or speaker here.
4. Paid generation (fal, ElevenLabs) needs a quoted price and approval first. Never print keys.
5. In the sandbox `.git` is read-only and downloads are blocked: hand the owner a ready `! command`.
6. Never commit or change `mcp-1.0.3/`, `Pasted *.png*` or `.DS_Store`.

## Saving context

- Start from the current plan in `docs/superpowers/plans/`; do not read old plans or the whole design.
  Find the section with `grep -n "^## "` and read only that.
- Never read whole: `run.gd` (grep the function), `strings.csv`, `sources.csv`, `*.tscn`, `*.import`,
  `library.tres`, `addons/`.
- Use the tools above instead of raw Godot output, which is thousands of lines.
