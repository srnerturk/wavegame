---
name: game-sounds
description: Add, change or produce sounds and music for this game, including paid generation and its limits. Use before touching game/sound, content/sounds or art/sounds.
---

# Sounds

`Run` tells `RunSounds` what happened → it picks an id → `Soundboard` plays the `SoundEntry` with that id
from `content/sounds/library.tres`. Nothing in the game depends on what is heard.

- `StrikeSounds` and `ProgressSounds` choose ids without nodes, so unit tests cover them.
- `VoiceLimiter`: 24 voices; `Priority` runs from `REST` to `DANGER`, and danger always gets through.
- `Ducker` lowers the rest during a special. The autoload `Music` survives scene changes.
- Style: real materials with a glassy light on top. Danger sounds like iron, wood and fire; the player like
  glass and light. Enemies do not shout.

## Adding a sound

1. First see whether an existing entry fits. The spells reuse `ice_chill`, `ember_seed_blast`, `mirror_flash`.
2. Otherwise write the prompt, quote the price and wait for approval. Models used so far, both on fal:
   `elevenlabs/sound-effects/v3`, `sonilo/v1.1/text-to-music`. Never submit a job again to recover it.
3. Downloads are blocked here: give the owner a ready `! curl` command into `art/sounds/raw/`.
4. Add a line per file to `art/sounds/sources.csv` (prompt, model, date), then run
   `blender -b -P art/sounds/prepare.py -- measure`, and the same without `-- measure` to write the files.
5. Add an entry in `content/sounds/entries` and to `library.tres`, then run
   `tools/test.sh soundboard run_sounds strike_sounds`.

Nobody has heard a sound until the owner has: choose by measurement and say so.

## Open

- Boss sounds are not made; the list is in `docs/superpowers/plans/2026-12-24-ses.md`.
- The commercial terms of fal, ElevenLabs and the music model are unchecked. Settle them before release.
