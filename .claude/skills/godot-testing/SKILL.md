---
name: godot-testing
description: Run and write tests for this Godot game, measure balance with bots, and get past known Godot and GUT traps. Use before writing any test, when a test or script fails oddly, or when a balance claim needs numbers.
---

# Testing this game

## Running

- `tools/test.sh NAME...` imports, runs the files in parallel (8 at once) and prints `ok` or the failures.
  `unit` is every unit test, `all` everything. Full logs: `$TMPDIR/wavegame/NAME.out`.
- `tools/test.sh import` after a new `class_name`, scene, text or picture; other modes import first.
- `tools/bot.sh MODE:SEED:SWORD...` plays whole runs. Use at least three (one per sword) after touching
  `run.gd`, enemies, the route or balance. Bots never dodge, so they have a low combo and earn less than a
  person; they are healed, so "hearts lost" shows danger.
- `MODE:SEED:SWORD:LEVEL` plays a harder level. "BOT end" gives the hearts lost in rooms and to the boss.
  One run says little: compare at least four seeds, the same ones on both sides.
- `tools/diary.sh [FILE...]` sums up runs of real people (`user://diary.jsonl`). Trials, bots and tests write nothing.
- Harmless noise: `noErr`, certificates, "resources still in use at exit", editor settings not saved.
- Known and not investigated: a rare Jolt `Condition "ref_count <= 0"` during runs.

## Writing

- See the test fail first, for the right reason. A missing class counts as red.
- `core` goes in `tests/unit`, scenes in `tests/integration`. Fakes only for ports: `ScriptedRandom`,
  `FakeWalls`; swords from `TestSwords`.
- A run rolls dice for critical blows: set `run.fortune = ScriptedRandom.new([99])` before it enters the tree (never critical), or `[0]`
  (always), when a test counts damage.
- Add every new shader to the list in `test_shaders.gd`: a broken shader draws nothing and stays silent.
- Set `Run._sword = null` (and `Run._level = 1`, `Run._chapter` back to the first) in `after_each` when a test starts the run
  scene: they are static and survive.

- The game has no keys that skip ahead. `BossTrial.begin(run)` (`tools/boss_trial.gd`) takes a run in the tree to the boss with six items.

## Traps

| Symptom | Cause |
|---|---|
| "Cannot infer the type" | `:=` on an untyped value, e.g. a nested Array; give the type |
| Off by a frame | `wait_physics_frames(1)` takes two ticks; measure with `Engine.get_physics_frames()` |
| Screen test passes but the game is shifted | test in a `SubViewport` of 1920x1080, as `test_screens.gd` does |
| Container stays too wide after its cards change | `queue_free()` acts a frame later; `remove_child()` first |
| Particles do not start | set `emitting` after the node is in the tree |
| Boss takes no damage | it is untouchable for `BossStages.CHANGE_SECONDS` when it enters or changes stage |
| Test fails now and then in the boss run | its items are random; `ward_seal` blocks the first blow |
| Autoload `Music` not found with `-s script.gd` | game classes compile too early; `load()` them after a frame, like `tools/bot.gd` |
