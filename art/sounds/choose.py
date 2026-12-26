"""Chooses among several takes of a new sound by measuring them, because nobody here can listen.

  blender -b -P art/sounds/choose.py -- DIRECTORY   prepares the best takes and writes their entries there

A take is worse the longer it is silent before it starts, the further its length is from the wanted one, and the
quieter or the more broken its recording is. A blow is also worse when it peaks late. What is heard often keeps
several takes. An entry is made as loud as its sound shall be heard, whatever the takes are like.
Without any usable take a sound is left as it is. The same takes always give the same choice.
The entries are not put into the game here: Godot has to import the recordings first (tools/fetch_sounds.sh).
"""
import csv
import math
import pathlib
import sys
from typing import NamedTuple

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import prepare


class Wish(NamedTuple):
    folder: str
    seconds: float
    kept: int
    # How loud the loudest tenth of a second is heard. For comparison: a sword swings at -18 to -24 dB, a cold
    # touch of an item is -33, and what warns of danger -10 to -15.
    heard_db: float
    bus: str = "Action"
    pitch_share: float = 0.0
    max_voices: int = 1
    gap_msec: int = 50
    priority: int = 0


WISHES = {
    "swing_antique_pistol": Wish("player", 0.4, 3, -23.0, pitch_share=0.06, max_voices=3),
    "pistol_heavy": Wish("player", 0.8, 2, -17.5, pitch_share=0.04, max_voices=2),
    "pistol_reload": Wish("player", 1.0, 2, -29.0, pitch_share=0.03),
    "pistol_loaded": Wish("player", 0.3, 2, -27.0, pitch_share=0.03, max_voices=2),
    "pistol_fan": Wish("player", 0.8, 2, -18.0, pitch_share=0.04),
    "special_meridian": Wish("specials", 1.8, 1, -12.5, bus="Effects", priority=3),
    "touch_fire": Wish("strikes", 0.3, 3, -33.0, pitch_share=0.08, max_voices=2, gap_msec=120),
    "touch_ice": Wish("strikes", 0.3, 3, -33.0, pitch_share=0.08, max_voices=2, gap_msec=120),
    "touch_spark": Wish("strikes", 0.3, 3, -32.0, pitch_share=0.08, max_voices=2, gap_msec=120),
    "boon_received": Wish("interface", 1.5, 1, -20.0, bus="Interface"),
    "candle_lit": Wish("interface", 1.3, 2, -22.0, bus="Interface", pitch_share=0.03, max_voices=2),
    "knight_returns": Wish("player", 2.1, 1, -14.0, bus="Effects", priority=4),
    "goal_unlocked": Wish("interface", 1.5, 1, -21.0, bus="Interface", max_voices=3),
}
MOST_DB = 0.0
LEAST_DB = -30.0
QUIET = 0.1
# A recording below this is as good as empty.
FAINTEST = 0.02
CLIPPED = 0.999
UNUSABLE = 10.0
# A further take is kept only when it is hardly worse than the best one.
SPREAD = 0.6
EDITS = "choose.py: chosen by measurement; prepare.py: trimmed, faded out, peak -3 dBFS"


class Take(NamedTuple):
    raw: str
    silence: float
    seconds: float
    peak_at: float
    raw_peak: float
    loudest_db: float
    fault: float


def loudest_db(samples):
    window = int(prepare.RATE * 0.1)
    energy = max(
        sum(s * s for s in samples[start:start + window]) / window
        for start in range(0, max(1, len(samples) - window), window // 2))
    return 10 * math.log10(max(energy, 1.0) / 32768 ** 2)


def judge(raw, sound_id):
    """None for a file that is no sound."""
    try:
        samples = prepare.read(prepare.HERE / "raw" / raw)
    except Exception as problem:
        print(f"UNREADABLE {raw} ({problem})")
        return None
    loudest = max(map(abs, samples), default=0)
    raw_peak = loudest / 32767
    if raw_peak < FAINTEST:
        return Take(raw, 0.0, 0.0, 0.0, raw_peak, -90.0, UNUSABLE)
    wish = WISHES[sound_id]
    first = next(i for i, s in enumerate(samples) if abs(s) > loudest * prepare.AUDIBLE)
    cut = prepare.shape(prepare.press(prepare.trim(samples, sound_id), sound_id))
    top = max(map(abs, cut))
    peak_at = next(i for i, s in enumerate(cut) if abs(s) == top) / prepare.RATE
    silence, seconds = first / prepare.RATE, len(cut) / prepare.RATE
    fault = silence * 2 + abs(seconds - wish.seconds) / wish.seconds
    if sound_id in prepare.BLOWS:
        fault += peak_at * 4
    if raw_peak < QUIET:
        fault += 1.0
    if raw_peak >= CLIPPED:
        fault += 0.2
    return Take(raw, silence, seconds, peak_at, raw_peak, loudest_db(cut), fault)


def describe(sound_id, files, takes):
    wish = WISHES[sound_id]
    level = wish.heard_db - sum(take.loudest_db for take in takes) / len(takes)
    recordings = "".join(
        f'[ext_resource type="AudioStream" path="res://content/sounds/{file}" id="{number}"]\n'
        for number, file in enumerate(files, 2))
    listed = ", ".join(f'ExtResource("{number}")' for number in range(2, len(files) + 2))
    return f"""[gd_resource type="Resource" script_class="SoundEntry" load_steps={len(files) + 2} format=3]

[ext_resource type="Script" path="res://game/sound/sound_entry.gd" id="1"]
{recordings}
[resource]
script = ExtResource("1")
id = &"{sound_id}"
recordings = Array[AudioStream]([{listed}])
bus = &"{wish.bus}"
volume_db = {round(max(LEAST_DB, min(MOST_DB, level)), 1)}
pitch_share = {wish.pitch_share}
max_voices = {wish.max_voices}
gap_msec = {wish.gap_msec}
priority = {wish.priority}
"""


def show(take, is_chosen):
    print(f"TAKE {'*' if is_chosen else ' '} {take.raw:<28}silence {take.silence * 1000:4.0f} ms  "
          f"length {take.seconds:4.2f} s  peak at {take.peak_at * 1000:4.0f} ms  "
          f"raw peak {take.raw_peak:4.2f}  fault {take.fault:5.2f}")


def main():
    entries = pathlib.Path(sys.argv[-1])
    table = prepare.HERE / "sources.csv"
    with open(table, newline="") as file:
        reader = csv.DictReader(file)
        columns, rows = reader.fieldnames, list(reader)
    for sound_id, wish in WISHES.items():
        own = [row for row in rows if row["sound_id"] == sound_id]
        there = [row["raw"] for row in own if (prepare.HERE / "raw" / row["raw"]).exists()]
        takes = [take for take in (judge(raw, sound_id) for raw in there) if take]
        takes.sort(key=lambda take: (take.fault, take.raw))
        chosen = [take for take in takes
                  if take.fault < min(UNUSABLE, takes[0].fault + SPREAD)][:wish.kept]
        for take in takes:
            show(take, take in chosen)
        if not chosen:
            print(f"NONE {sound_id}")
            continue
        files = [f"{wish.folder}/{sound_id}_{number:02}.wav" for number in range(1, len(chosen) + 1)]
        by_raw = {take.raw: file for take, file in zip(chosen, files)}
        for raw, file in by_raw.items():
            prepare.prepare(prepare.HERE / "raw" / raw, sound_id, prepare.SOUNDS / file)
        for row in own:
            row["file"] = by_raw.get(row["raw"], "")
            row["edits"] = EDITS if row["file"] else ""
        (entries / f"{sound_id}.tres").write_text(describe(sound_id, files, chosen))
    with open(table, "w", newline="") as file:
        writer = csv.DictWriter(file, columns, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


if __name__ == "__main__":
    main()
