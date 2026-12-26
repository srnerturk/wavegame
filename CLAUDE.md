# Işık Kılıcı

Godot 4.6 dungeon roguelike in typed GDScript: isometric, light-beam swords, ~10 minute runs, PC.
The owner plays and decides; answer in Turkish, in plain full sentences, outcome first.

## Where things are

| Path | What | May depend on |
|---|---|---|
| `core/domain` | rules: beams, items, spells, enemies, combo, shop, route | nothing |
| `core/application` | `RunSession` (one run), `ArenaSession` (one fight), `StrikeReport`, `SpellCast` | domain |
| `adapters` | walls, chance, sword resources, `Ground` (2D rules ↔ 3D world), `Relief` (how high the ground is) | core |
| `game` | scenes, enemies, effects, HUD, menus, sound; starts in `game/menu`, `game/run/run.gd` wires a run | everything |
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
tools/demo.sh                 # the owner tries chapters and bosses: 0-4, B, L
tools/diary.sh                # sums up the real runs written down on this computer
art/build.sh items/icons.py   # rebuild models or pictures
tools/hitch.sh                # the owner runs it: does the first use of an effect halt the game?
tools/look.sh COMMIT          # the owner runs it: real pictures of that commit and of now
```

## Load a skill before working on

| Work | Skill |
|---|---|
| running or writing tests, measuring balance, odd Godot failures | `godot-testing` |
| items, enemies, spells, rooms, prices, combo | `game-rules` |
| effects, shaders, warnings, HUD, screens, texts | `game-visuals` |
| models, animations, icons | `blender-art` |
| sounds, music | `game-sounds` |

## Agents (`.claude/agents`)

| Agent | Owns |
|---|---|
| `gameplay-engineer` | rules, enemies, player, saving, `run.gd` |
| `level-designer` | rooms, paths, chapters |
| `interface-engineer` | menus, HUD, cards, texts |
| `effects-artist` | shaders, particles, warnings |
| `model-artist` | Blender models, clips, pictures |
| `sound-designer` | sounds, music, sources |
| `cinematic-director` | 10-15 s cinematics |
| `storyteller` | story, subtitles, narration texts |
| `turkish-editor` | judges the Turkish of story and dialogue, changes nothing |
| `playtester` | finds bugs, measures balance, changes nothing |

- Small or connected work: do it yourself. Delegate large, separate pieces, and give the plan's path, the
  task's number, the calls between the pieces, and what is out of scope.
- Run agents together only when their folders do not meet. They cannot ask the owner: bring questions here.
- Check their work yourself with `tools/test.sh all` before saying it is done.

## How we work

A new chapter starts from `docs/superpowers/specs/2026-12-25-bolum-rehberi.md`: what stays, what is new, what to touch.
Update it at the end of every polish phase.

1. Written plan per phase → owner approves → test-first code → owner plays → feedback.
2. Tick the plan while working; when a number changes, change the design document too.
3. Say plainly what was not seen or heard: there is no window or speaker here.
4. Every text exists in Turkish and English (`strings.csv`); "Blade of Light" is only a code name.
5. Paid generation (fal, ElevenLabs) needs a quoted price and approval first. Never print keys.
6. Work branches start from `development`; `main` is only for releases. A merge into `main` packs the game and drafts a release (`.github/workflows/release.yml`). Raise `config/version` in
   `project.godot` once the last version is published.
7. In the sandbox `.git` is read-only and downloads are blocked: hand the owner a ready `! command`.
8. Never commit or change `mcp-1.0.3/`, `Pasted *.png*` or `.DS_Store`.

## Saving context

- Start from `docs/superpowers/plans/yol-haritasi.md` (roadmap) and the plan it names; do not read old plans or the whole design.
  Find the section with `grep -n "^## "` and read only that.
- Never read whole: `run.gd` (grep the function), `strings.csv`, `sources.csv`, `*.tscn`, `*.import`,
  `library.tres`, `addons/`.
- Use the tools above instead of raw Godot output, which is thousands of lines.
