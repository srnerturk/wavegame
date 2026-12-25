---
name: game-rules
description: How the rules of this game fit together and what to touch when adding or balancing items, enemies, spells, swords, rooms, prices or combo. Use before changing anything in core/ or in game/enemies.
---

# Rules

Numbers live in the code and in the design document
(`docs/superpowers/specs/2026-12-24-isik-kilici-roguelike-design.md`, sections 3-7). Change both.

## Flow of a blow

`Run._on_slash_requested` → `ArenaSession.try_swing` (`SwingSeries` → `Inventory.shape`) → `Swing` of
`PlacedBeam`s → `RunSession.strike(swing, targets)` → `StrikeReport` → `Run._show_*`.
The beam is the attack: `Beam.covers()` decides who is hit, and `BeamMesh` draws the same beam.
Harm without a sword (traps, bombers, trail, fire) goes through `damage_enemies` or `burn`.

## Critical blows

`CriticalLight` rolls once per swing (`ArenaSession.try_swing`): 5%, at most 35% with items; `BLIND_SPOT` is sure after a
dash. It has its own dice (`Run.fortune`), so rooms and shops of a seed stay the same. A critical swing hits twice as hard
and leaves a `StrikeReport.Blast.critical` on the first enemy it wounds; that enemy is spared by the blast. Only `SLASH` swings:
never specials, spells, echoes, chains or blasts. Without dice nothing is critical: that is how most tests run.
`RunSession.critical_landed` feeds the goals and the diary.

## Run

`RunRoute`: 8 rooms, a spell after room 2, shops after 3 and 7, a hard door before 5, then the boss.
States: `FIGHTING, DOOR_OPEN, SHOPPING, REWARD, LEARNING, ENDED`. A new kind of step needs
`RunRoute.Kind`, `RunSession._advance`, `Run._show_next_step`, and `tools/bot_player.gd`.

## Economy

- Score = base points × combo (up to 10). Gold = base points × 1 to 2. They were split because a long
  combo bought the whole shop.
- Base income is about 30 per budget unit: 2,520 before shop 1, 5,340 more before shop 2.
- Goal: one or two items per shop, so that buying is a choice. Check with `tools/bot.sh`.

## Difficulty levels

- `Difficulty.at(level)`, 1 to 5 per chapter, holds every number; level 1 is the game as it was made.
- Item prices follow the budget, because more enemies pay more. Only a boss gets more health.
- `Progress.open_level(chapter)`: slaying the boss on a level opens the next one. The menu sets `Run._level`.
- Never shorten a warning to make a level harder. An elite only comes once its ordinary kind is known.

## Balance of swords

Compare area × damage × swings per second, averaged over the three-blow series. Hammer ≈ 1.4 × dawn on
paper; it has to stand in the crowd. `widened()` grows an arc's angle, a line's width and a burst's
*area*; widening a burst's radius made the hammer 2.8 × dawn.

## Adding

| Thing | Touch |
|---|---|
| Item | `ItemCatalog` (id, price, power), its rule (`Item.with_*`, or `inventory.has(ID)` where it acts), `ITEM_<ID>` and `ITEM_<ID>_EFFECT` texts, a picture function named after the id in `art/items/icons.py` |
| Goal | `GoalCatalog`, `ProgressTracker`, a `GOAL_<ID>` text |
| Enemy | `EnemyCatalog`, a scene and script under `game/enemies` extending `Enemy` or `RangedEnemy`, `EnemySpawner`, a model, its warning sound in `RunSounds.WINDUPS` |
| Spell | `Spell`, `ArenaSession._enchant`, `SpellEffect.create`, `Run._on_spell_requested`, `RunSounds.SPELLS`, `SPELL_<ID>` texts, a picture |
| Sword | a `.tres` in `content/swords`, `Run.SWORDS`, model, `SpecialEffect.create`, swing and special sounds, `SWORD_<ID>` texts |
| Room | a scene in `game/rooms`, `Run.LAYOUTS`, `LayoutCatalog` |

## Rules that are easy to break

- Every attack advances inside `Enemy._act()`. Freezing relies on that: never time an attack with a tween.
- Every blow that can hurt the player shows a warning first, and it can be escaped.
- Blasts, chains and echoes never start another one, so nothing loops forever.
- The boss does not freeze, is slowed only a little, and burns four times as hot.
- `Enemy.vary` changes size and tone of the body only, never `body_radius`. Elites and bosses keep their size.
- An enemy's `slow`, `freeze` and `burn` only show the state. The truth is in `ArenaSession.Combatant`.
