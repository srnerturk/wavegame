"""Turns raw recordings into the game's sounds.

  blender -b -P art/sounds/prepare.py -- measure   shows how every raw recording is shaped
  blender -b -P art/sounds/prepare.py              writes the chosen ones listed in sources.csv

Each sound starts at once, is cut to its length, fades out and peaks at -3 dBFS.
A loop (.ogg) has its end blended into its beginning and is set to an average level instead.
A score (.ogg) accompanies one scene: it keeps its shape, is set to an average level and fades out.
A recording that has not been downloaded is skipped, and the game keeps the file it has.
Runs in Blender because it can read MP3 and M4A.
"""
import array
import csv
import math
import pathlib
import sys
import wave
from typing import NamedTuple

import aud
import numpy

HERE = pathlib.Path(__file__).parent
SOUNDS = HERE.parent.parent / "content" / "sounds"
RATE = 48000
BEST_QUALITY = 3
PEAK = 10 ** (-3 / 20) * 32767
AUDIBLE = 10 ** (-34 / 20)
# A blow must be heard the moment it lands, so a soft run-up to it is cut away.
STRUCK = 10 ** (-18 / 20)
BLOWS = {"hit_beam", "hit_finisher", "enemy_death", "enemy_death_crowd", "player_hurt",
         "player_ward_block", "shield_block", "shield_break", "mirror_flash", "chain_spark",
         "arrow_release", "bomber_blast", "spikes_rise", "ui_move", "ui_confirm",
         "statue_break", "icicle_fall", "bell_toll", "swing_daggers",
         "golem_fist", "golem_crash",
         "librarian_slam", "shelf_crash", "ink_splash", "light_bursts",
         "edge_cling", "whelp_stuck", "anchor_hit", "throne_falls", "sun_returns", "crown_rolls",
         "swing_antique_pistol", "pistol_heavy", "pistol_fan", "pistol_loaded",
         "touch_fire", "touch_ice", "touch_spark"}
# These fade away slowly, and even the quiet end belongs to them.
FADING = 10 ** (-50 / 20)
SLOW_FADERS = {"player_death", "player_ward_block", "bomber_blast", "special_ready",
               "special_sunrise", "special_horizon", "special_sunfall", "combo_tier_up",
               "door_open", "heart_buy", "low_heart", "run_won",
               "candles_out", "floor_cracks", "golem_roar", "golem_burst", "sun_shard",
               "sword_awakening", "sun_breaks",
               "gate_slam", "narrator",
               "bell_toll", "commander_roar", "commander_freeze", "commander_rise",
               "commander_fall", "special_thousand_cuts", "special_comet_tail",
               "rampart_gate", "frost_spread", "army_wakes",
               "golem_fist", "golem_crash",
               "librarian_slam", "shelf_crash", "images_awake", "light_swallowed", "light_bursts",
               "sage_roar", "sage_fall",
               "edge_fall", "throne_falls", "king_roar", "sun_returns", "king_fall", "crown_rolls",
               "pistol_heavy", "special_meridian", "boon_received", "candle_lit", "knight_returns",
               "goal_unlocked"}
# One sharp peak would keep all the rest too quiet, so it is pressed down by this much.
PRESSED_DB = {"shieldbearer_windup": 5, "ember_warning": 3, "spikes_warning": 6,
              "bomber_blast": 5, "special_sunfall": 9, "special_horizon": 4,
              "narrator": 5, "candles_out": 4, "floor_cracks": 8, "gate_slam": 8, "sun_shard": 5,
              "sword_awakening": 5,
              "army_wakes": 9, "frost_spread": 9, "commander_rise": 5, "icicle_warning": 7,
              "icicle_fall": 5, "statue_break": 5, "soldier_freeze": 4, "soldier_rise": 5,
              "special_comet_tail": 3, "rampart_aim": 6,
              "golem_windup": 3, "golem_fist": 9, "golem_charge": 4, "golem_run": 5,
              "golem_crash": 3, "commander_windup": 8,
              "page_windup": 6, "scribe_windup": 5, "librarian_windup": 8, "librarian_slam": 9,
              "images_awake": 6, "shelf_warning": 7, "shelf_crash": 8, "sage_windup": 6,
              "ink_splash": 5, "light_bursts": 4, "sage_roar": 3, "sage_fall": 6,
              "edge_fall": 6, "edge_cling": 8, "whelp_windup": 7, "whelp_stuck": 3, "anchor_swing": 3,
              "anchor_hit": 5, "terrace_cracks": 8, "throne_falls": 4, "helmet_cracks": 9,
              "sun_returns": 9, "king_fall": 3, "crown_rolls": 6}
LEAD_IN = int(RATE * 0.002)
LONGEST = {
    "swing_dawn": 0.35, "swing_spear": 0.4, "swing_hammer": 0.7, "swing_finisher": 0.6,
    "dash": 0.3, "player_hurt": 0.5, "player_death": 1.8, "player_ward_block": 0.7,
    "hit_beam": 0.2, "hit_finisher": 0.45, "enemy_death": 0.5, "enemy_death_crowd": 1.1,
    "shield_block": 0.35, "shield_break": 0.8, "ember_seed_blast": 0.5, "chain_spark": 0.3,
    "mirror_flash": 0.35, "light_trail": 0.3, "ice_chill": 0.4,
    "runner_windup": 0.4, "swarm_windup": 0.3, "shieldbearer_windup": 0.6, "archer_aim": 1.0,
    "arrow_release": 0.35, "bomber_fuse": 1.0, "bomber_blast": 1.0, "ember_warning": 1.2,
    "enemy_emerge": 0.4,
    "spikes_warning": 0.7, "spikes_rise": 0.4, "flame_warning": 0.7, "fire_burn": 2.0,
    "special_ready": 0.8, "special_windup": 0.4, "special_sunrise": 1.5, "special_horizon": 1.4,
    "special_sunfall": 1.8, "black_hole_pull": 0.4,
    "combo_tier_up": 0.6, "ui_confirm": 0.25, "ui_move": 0.1, "door_open": 1.2, "shop_buy": 0.6,
    "heart_buy": 0.7, "low_heart": 1.2, "run_won": 3.0,
    "candles_out": 2.0, "floor_cracks": 3.0, "golem_roar": 2.5, "golem_burst": 3.5, "sun_shard": 3.0,
    "sword_awakening": 3.0,
    "sun_breaks": 3.5, "gate_slam": 2.5, "narrator": 5.0,
    "swing_daggers": 0.35, "swing_whip": 0.5,
    "special_thousand_cuts": 1.5, "special_comet_tail": 1.6,
    "soldier_freeze": 0.6, "statue_break": 0.7, "soldier_rise": 0.8,
    "wolf_growl": 0.5, "wolf_leap": 0.5, "rampart_aim": 1.0, "bell_toll": 2.3,
    "icicle_warning": 0.9, "icicle_fall": 0.7,
    "commander_roar": 2.5, "commander_cut": 0.8, "commander_lunge": 1.0, "ice_crescent": 1.1,
    "commander_freeze": 1.8, "commander_rise": 2.5, "commander_fall": 3.5,
    "rampart_gate": 2.5, "frost_spread": 3.0, "army_wakes": 3.0,
    "golem_windup": 0.9, "golem_fist": 1.4, "golem_charge": 1.0, "golem_run": 2.0,
    "golem_crash": 1.9, "commander_windup": 0.7,
    "page_windup": 0.5, "scribe_windup": 0.9, "scribe_notes": 0.6, "librarian_windup": 0.9,
    "librarian_slam": 1.3, "librarian_listens": 0.6, "mimic_wake": 1.0, "mimic_windup": 0.6,
    "mirage_split": 1.1, "images_awake": 1.2, "shelf_warning": 1.0, "shelf_crash": 1.4,
    "sage_windup": 0.9, "ink_splash": 0.8, "light_swallowed": 3.0, "light_bursts": 2.2,
    "sage_roar": 2.5, "sage_fall": 3.5,
    "edge_fall": 1.4, "edge_cling": 0.8, "hollow_windup": 0.6, "whelp_windup": 0.6, "whelp_stuck": 0.7,
    "anchor_swing": 1.5, "anchor_chain": 0.9, "anchor_hit": 0.9, "banners_tighten": 1.0,
    "iron_ball_swing": 1.2, "terrace_cracks": 1.2, "throne_windup": 1.0, "throne_teeter": 2.0,
    "throne_falls": 2.5, "king_windup": 1.0, "king_cut": 1.0, "king_roar": 2.5, "helmet_cracks": 2.0,
    "sun_returns": 3.5, "king_fall": 3.5, "crown_rolls": 3.5,
    "swing_antique_pistol": 0.45, "pistol_heavy": 0.9, "pistol_reload": 0.7, "pistol_loaded": 0.35,
    "pistol_fan": 0.8, "special_meridian": 1.9,
    "touch_fire": 0.35, "touch_ice": 0.35, "touch_spark": 0.3,
    "boon_received": 1.6, "candle_lit": 1.4, "knight_returns": 2.2, "goal_unlocked": 1.6,
}
# The encoder garbles an incomplete last block, which would click at every turn of a loop.
BLOCK = 1024
OUTRO = 10 ** (-14 / 20)
LOOP_PEAK = 10 ** (-2 / 20)


class Loop(NamedTuple):
    channels: int
    average_db: float
    blend_seconds: float


LOOPS = {
    # Heard from a place, so it needs one channel.
    "fire_bar_loop": Loop(1, -20.0, 0.3),
    "dungeon_ambience": Loop(2, -30.0, 1.0),
    "music_fight": Loop(2, -20.0, 2.0),
    "music_shop": Loop(2, -20.0, 2.0),
    "music_ramparts_fight": Loop(2, -20.0, 2.0),
    "music_ramparts_calm": Loop(2, -20.0, 2.0),
    "music_golem": Loop(2, -20.0, 2.0),
    "music_commander": Loop(2, -20.0, 2.0),
    "music_library_calm": Loop(2, -20.0, 2.0),
    "music_library_fight": Loop(2, -20.0, 2.0),
    "music_sage": Loop(2, -20.0, 2.0),
    "music_palace_calm": Loop(2, -20.0, 2.0),
    "music_palace_fight": Loop(2, -20.0, 2.0),
    "music_king": Loop(2, -20.0, 2.0),
    # The storm surrounds the whole yard, but it comes from one place like every other danger.
    "snowstorm": Loop(1, -24.0, 1.0),
}
# Where a loop ends, when the recording grows quiet long before its end.
LOOP_ENDS = {"music_golem": 75.0}
# By average level.
SCORES = {"music_opening": -20.0, "music_first_light": -20.0,
          "music_ramparts_opening": -20.0, "music_awakening": -20.0,
          "music_library_opening": -20.0, "music_light_returns": -20.0,
          "music_palace_opening": -20.0, "music_dawn": -20.0}
SCORE_FADE_SECONDS = 1.5
# Where the scene begins, when the recording takes longer to get going than the story may.
SCORE_STARTS = {"music_awakening": 3.5, "music_light_returns": 3.0}
SCORE_RISE_SECONDS = 0.3


def read(raw):
    sound = aud.Sound.file(str(raw)).rechannel(1).resample(RATE, BEST_QUALITY)
    return array.array("h", (
        int(max(-1.0, min(1.0, sample)) * 32767) for sample in sound.data()[:, 0]))


def trim(samples, sound_id):
    loudest = max(map(abs, samples))
    opening = loudest * (STRUCK if sound_id in BLOWS else AUDIBLE)
    first = next(i for i, sample in enumerate(samples) if abs(sample) > opening)
    ending = loudest * (FADING if sound_id in SLOW_FADERS else AUDIBLE)
    last = max(i for i, sample in enumerate(samples) if abs(sample) > ending)
    start = max(0, first - LEAD_IN)
    return samples[start:min(last + LEAD_IN, start + int(LONGEST[sound_id] * RATE))]


def press(samples, sound_id):
    drive = 10 ** (PRESSED_DB.get(sound_id, 0) / 20)
    if drive == 1:
        return samples
    loudest = max(map(abs, samples))
    return array.array("h", (
        int(32767 * math.tanh(sample / loudest * drive)) for sample in samples))


def shape(samples):
    gain = PEAK / max(map(abs, samples))
    fade = min(int(RATE * 0.04), len(samples) // 3)
    last = len(samples)
    return array.array("h", (
        int(sample * gain * min(1.0, index / LEAD_IN, (last - index) / fade))
        for index, sample in enumerate(samples)))


def write(samples, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as sound:
        sound.setnchannels(1)
        sound.setsampwidth(2)
        sound.setframerate(RATE)
        sound.writeframes(samples.tobytes())


def read_loop(raw, channels):
    sound = aud.Sound.file(str(raw)).rechannel(channels).resample(RATE, BEST_QUALITY)
    return numpy.array(sound.data(), dtype=numpy.float32)


def cut_outro(samples):
    """A song that dies away at its end would leave a hole in the loop."""
    def average(part):
        return float(numpy.sqrt((part ** 2).mean()))
    quiet = average(samples) * OUTRO
    while average(samples[-RATE:]) < quiet:
        samples = samples[:-RATE]
    return samples


def blend_ends(samples, seconds):
    """Lays the end over the beginning, so the last sample runs on into the first."""
    loud = numpy.flatnonzero(abs(samples).max(axis=1) > abs(samples).max() * AUDIBLE)
    samples = samples[loud[0]:loud[-1] + 1]
    length = int(seconds * RATE)
    samples = samples[(len(samples) - length) % BLOCK:]
    angle = numpy.linspace(0.0, numpy.pi / 2, length, dtype=numpy.float32)[:, None]
    blended = samples[:-length].copy()
    blended[:length] = blended[:length] * numpy.sin(angle) + samples[-length:] * numpy.cos(angle)
    return blended


def level(samples, average_db):
    """The average is a plain RMS, which only comes close to a loudness in LUFS."""
    average = float(numpy.sqrt((samples ** 2).mean()))
    gain = min(10 ** (average_db / 20) / average, LOOP_PEAK / float(abs(samples).max()))
    return samples * gain


def write_loop(samples, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    channels = aud.CHANNELS_STEREO if samples.shape[1] == 2 else aud.CHANNELS_MONO
    aud.Sound.buffer(numpy.ascontiguousarray(samples, dtype=numpy.float32), RATE).write(
        str(path), RATE, channels, aud.FORMAT_S16, aud.CONTAINER_OGG, aud.CODEC_VORBIS, 160000)


def begin_at(samples, seconds):
    if seconds == 0.0:
        return samples
    samples = samples[int(seconds * RATE):].copy()
    length = int(SCORE_RISE_SECONDS * RATE)
    samples[:length] *= numpy.linspace(0.0, 1.0, length, dtype=numpy.float32)[:, None]
    return samples


def fade_out(samples, seconds):
    length = int(seconds * RATE)
    samples[-length:] *= numpy.linspace(1.0, 0.0, length, dtype=numpy.float32)[:, None]
    return samples


def prepare(raw, sound_id, path):
    if sound_id in SCORES:
        score = begin_at(read_loop(raw, 2), SCORE_STARTS.get(sound_id, 0.0))
        write_loop(level(fade_out(score, SCORE_FADE_SECONDS), SCORES[sound_id]), path)
    elif sound_id in LOOPS:
        loop = LOOPS[sound_id]
        recording = read_loop(raw, loop.channels)
        if sound_id in LOOP_ENDS:
            recording = recording[:int(LOOP_ENDS[sound_id] * RATE)]
        samples = blend_ends(cut_outro(recording), loop.blend_seconds)
        write_loop(level(samples, loop.average_db), path)
    else:
        write(shape(press(trim(read(raw), sound_id), sound_id)), path)


def measure(rows):
    print("raw                     silence  peak at  length   body  brightness   raw peak")
    for row in rows:
        if row["sound_id"] in LOOPS or row["sound_id"] in SCORES:
            continue
        samples = read(HERE / "raw" / row["raw"])
        loudest = max(map(abs, samples))
        first = next(i for i, sample in enumerate(samples) if abs(sample) > loudest * AUDIBLE)
        cut = press(trim(samples, row["sound_id"]), row["sound_id"])
        top = max(map(abs, cut))
        peak_at = next(i for i, sample in enumerate(cut) if abs(sample) == top)
        body = (sum(s * s for s in cut) / len(cut)) ** 0.5 / top
        crossings = sum(a < 0 <= b for a, b in zip(cut, cut[1:])) / (len(cut) / RATE)
        print(f"{row['raw']:<24}{first / 48:5.0f} ms{peak_at / 48:6.0f} ms{len(cut) / 48:5.0f} ms"
              f"{body:7.2f}{crossings:9.0f} Hz{loudest / 32767:10.2f}")


def main():
    with open(HERE / "sources.csv", newline="") as table:
        listed = list(csv.DictReader(table))
    rows = [row for row in listed if (HERE / "raw" / row["raw"]).exists()]
    if len(rows) < len(listed):
        print(f"{len(listed) - len(rows)} recordings are not downloaded yet and are skipped")
    if sys.argv[-1] == "measure":
        measure(rows)
        return
    for row in rows:
        if row["file"]:
            prepare(HERE / "raw" / row["raw"], row["sound_id"], SOUNDS / row["file"])
            print(row["file"])


if __name__ == "__main__":
    main()
