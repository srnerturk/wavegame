"""Starts the bots of player_bot.gd and sums up their runs. Started by career.sh, which explains it."""
import collections
import json
import math
import os
import pathlib
import statistics
import subprocess
import sys
import time

LOGS = pathlib.Path(os.environ["LOGS"])
AT_ONCE = min(8, int(os.environ.get("AT_ONCE", 4)))
SECONDS_A_RUN = 40
# A difference counts when chance alone would show it in one of twenty cases, that is in one direction.
SURE = 1.64
# A step this many times as large as the usual one is a jump.
JUMP = 2.5
LEAST_VISITS = 4
# The share of runs the plan wants to be won on every level, with what a player has by then (Plan 8, section D).
# Levels 2 and 4 of the average player lie in between. No field may be 0% or 100%.
BANDS = {
    "beginner": {1: (0.30, 0.99)},
    "average": {1: (0.60, 0.80), 2: (0.47, 0.68), 3: (0.35, 0.55), 4: (0.25, 0.43), 5: (0.15, 0.30)},
    "expert": {5: (0.40, 0.65)},
}
MOST_RUNS_WHEN_STUCK = 6
RESULTS = LOGS / "player_runs.jsonl"


def play(name, env, seconds):
    out = open(LOGS / f"player_{name}.out", "w")
    command = ["timeout", str(seconds), os.environ["GODOT"], "--headless", "--fixed-fps", "60", "--path",
               os.environ["COPY"], "--log-file", str(LOGS / f"player_{name}.log"), "-s", "tools/player_start.gd"]
    return subprocess.Popen(command, env={**os.environ, **env}, stdout=out, stderr=subprocess.STDOUT)


def wait_for(starts):
    """Never more than AT_ONCE at a time. Returns the runs and the errors by process."""
    waiting, running = list(starts), []
    try:
        while waiting or running:
            running = [process for process in running if process.poll() is None]
            while waiting and len(running) < AT_ONCE:
                running.append(play(*waiting.pop(0)))
            time.sleep(0.2)
    finally:
        for process in running:
            process.terminate()
    runs, errors = [], collections.Counter()
    for name, _env, _seconds in starts:
        text = (LOGS / f"player_{name}.out").read_text(errors="replace").splitlines()
        own = [json.loads(line[4:]) for line in text if line.startswith("RUN ")]
        for run in own:
            run["process"] = name
        runs += own
        for i, line in enumerate(text):
            if line.startswith("NOTE "):
                errors[line[5:]] += 1
            if "SCRIPT ERROR" in line or "Parse Error" in line:
                errors[(line.strip() + " " + (text[i + 1].strip() if i + 1 < len(text) else ""))[:200]] += 1
    return runs, errors


def numbers(text):
    found = []
    for part in text.split(","):
        first, _, last = part.partition("-")
        found += range(int(first), int(last or first) + 1)
    return found


def lost(run):
    return sum(sum(room["lost"].values()) for room in run["rooms"])


def most(tallies, count=3):
    return ", ".join(f"{name} {number:g}" for name, number in tallies.most_common(count)) or "-"


def sources(runs):
    taken = collections.Counter()
    for run in runs:
        for room in run["rooms"]:
            taken.update({name: int(number) for name, number in room["lost"].items()})
    return taken


def mean(values):
    values = list(values)
    return sum(values) / len(values) if values else 0.0


def table(runs, keys):
    groups = collections.defaultdict(list)
    for run in runs:
        groups[tuple(run[key] for key in keys)].append(run)
    print("  ".join(f"{key[:8]:<8}" for key in keys)
          + "  runs  won  min  boss reached  lost/room  gold  items  died in             died by")
    for group, own in sorted(groups.items(), key=lambda pair: [str(part) for part in pair[0]]):
        dead = [run for run in own if run["outcome"] == "died"]
        rooms = [room for run in own for room in run["rooms"]]
        print("  ".join(f"{str(part)[:8]:<8}" for part in group)
              + f"{len(own):6}{mean(run['outcome'] == 'won' for run in own):5.0%}"
              f"{mean(run['seconds'] for run in own) / 60:5.1f}{mean(run['died_in'] == 'boss' for run in own):14.0%}"
              f"{sum(map(lost, own)) / max(1, len(rooms)):11.1f}{mean(run['gold'] for run in own):6.0f}"
              f"{mean(len(run['items']) for run in own):7.1f}"
              f"  {most(collections.Counter(run['died_in'] for run in dead)):<19} "
              f"{most(collections.Counter(run['slain_by'] for run in dead))}")


def rooms_table(runs):
    print("\nroom      hearts lost  seconds  (runs that got there)")
    by_room = collections.defaultdict(list)
    for run in runs:
        for room in run["rooms"]:
            by_room["boss" if room["is_boss"] else str(int(room["number"]))].append(room)
    for number, rooms in sorted(by_room.items()):
        print(f"{number:<10}{mean(sum(room['lost'].values()) for room in rooms):11.1f}"
              f"{mean(room['seconds'] for room in rooms):9.0f}  ({len(rooms)})")


def warn_of_errors(errors):
    """A bot whose thinking breaks off still plays, only worse. That looks like a hard game."""
    broken = sum(count for error, count in errors.items() if "SCRIPT ERROR" in error)
    if broken:
        print(f"DO NOT TRUST THESE NUMBERS: {broken} script errors, listed at the end.\n")


def tell_trouble(runs, errors, expected=None):
    troubled = [run for run in runs if run["outcome"] == "trouble"]
    if troubled:
        print("\nRuns that did not come to an end:")
    for run in troubled:
        print("  {player}:{chapter}:{level}:{sword}:{seed}".format(**run), run["trouble"][:260])
    if expected and len(runs) < expected:
        print(f"\n{expected - len(runs)} of {expected} runs are missing: their process ended or ran out of time.")
    for error, count in errors.most_common(12):
        print(f"\n{count} x {error}")


def tell_runs(runs):
    if len({run["player"] for run in runs}) > 1:
        table(runs, ["player"])
        print()
    table(runs, ["player", "chapter", "level", "sword"])
    print()
    table(runs, ["player", "chapter", "level"])
    rooms_table(runs)
    print("\ntook most hearts:", most(sources(runs), 8))


def rooms_of(runs):
    """What every room took, by its number: mean, error of the mean, visits."""
    taken = collections.defaultdict(list)
    for run in runs:
        for room in run["rooms"]:
            taken["boss" if room["is_boss"] else int(room["number"])].append(sum(room["lost"].values()))
    told = {}
    for number, values in taken.items():
        middle = mean(values)
        # A room that took nothing so far may still take something: never surer than one heart in all visits.
        spread = max(1 / len(values), sum((value - middle) ** 2 for value in values) / max(1, len(values) - 1))
        told[number] = (middle, math.sqrt(spread / len(values)), len(values))
    return told


def step_between(easier, harder):
    """How many hearts a room takes more, and the error of that. Compares the same rooms only: who dies early
    has seen nothing but the easy ones. None when there are too few of them."""
    before, after = rooms_of(easier), rooms_of(harder)
    shared = [number for number in before if number in after
              and min(before[number][2], after[number][2]) >= LEAST_VISITS]
    if not shared:
        return None
    return (mean(after[number][0] - before[number][0] for number in shared),
            math.sqrt(sum(before[number][1] ** 2 + after[number][1] ** 2 for number in shared)) / len(shared),
            len(shared))


def mark(step, others):
    if step is None:
        return "too few runs"
    rise, error, _shared = step
    if rise < -SURE * error:
        return "EASIER"
    if rise <= 0:
        return "NOT HARDER (by chance?)"
    usual = [other[0] for other in others if other]
    if len(usual) > 1 and rise > JUMP * max(statistics.median(usual), 0.02) and rise - statistics.median(usual) > SURE * error:
        return "JUMP"
    return "harder" if rise > SURE * error else "harder? (within the error)"


def tell_steps(title, steps):
    print(f"\n{title:<28}hearts more per room  error  rooms  verdict")
    for name, step in steps.items():
        others = [other for key, other in steps.items() if key != name]
        told = f"{step[0]:+20.2f}{SURE * step[1]:7.2f}{step[2]:7}" if step else " " * 34
        print(f"{name:<28}{told}  {mark(step, others)}")


def likely_share(won, count):
    """Between which shares the true one lies, nine times in ten."""
    share, spread = won / count, SURE ** 2 / count
    middle = (share + spread / 2) / (1 + spread)
    width = SURE * math.sqrt(share * (1 - share) / count + spread / 4 / count) / (1 + spread)
    return middle - width, middle + width


def judge(player, level, won, count):
    least, most_ = BANDS.get(player, {}).get(level, (0.01, 0.99))
    low, high = likely_share(won, count)
    if high < least:
        return "TOO HARD"
    if low > most_:
        return "TOO EASY"
    if won / count < least:
        return "hard?"
    return "easy?" if won / count > most_ else "ok"


def tell_bands(player, cells, chapters, levels):
    print("\nshare won against the plan  (capital letters: more than chance; ?: may be chance)")
    print("wanted      " + "".join("{:<17}".format("{:.0%}-{:.0%}".format(
        *BANDS.get(player, {}).get(level, (0.01, 0.99)))) for level in levels))
    for chapter in chapters:
        row = ""
        for level in levels:
            own = cells.get((chapter, level), [])
            won = sum(run["outcome"] == "won" for run in own)
            row += f"{won / len(own):4.0%} {judge(player, level, won, len(own)):<12}" if own else " " * 17
        print(f"chapter {chapter}   {row}")
    if any(run.get("gear") != "earned" for own in cells.values() for run in own):
        print("These runs did not have the equipment of that moment. Only gear=earned can be held against the plan.")


def tell_stuck(careers):
    """How many runs it takes to pass a level."""
    needed = collections.defaultdict(list)
    for own in careers:
        first = own[0]
        needed[first["player"], int(first["chapter"]), int(first["level"])].append(
            len(own) if own[-1]["outcome"] == "won" else math.inf)
    print("player    chapter  level  tries  passed  median runs  slowest  verdict")
    for (player, chapter, level), counts in sorted(needed.items()):
        median = statistics.median_high(counts)
        passed = mean(count < math.inf for count in counts)
        slow = mean(count > MOST_RUNS_WHEN_STUCK for count in counts)
        verdict = "TOO SLOW" if median > MOST_RUNS_WHEN_STUCK else f"{slow:.0%} need more than {MOST_RUNS_WHEN_STUCK}" if slow else "ok"
        print(f"{player:<10}{chapter:7}{level:7}{len(counts):7}{passed:8.0%}{median:13}{max(counts):9}  {verdict}")


def tell_grid(runs):
    """Whether every chapter and every level is harder than the one before."""
    for player in sorted({run["player"] for run in runs}):
        cells = collections.defaultdict(list)
        for run in runs:
            if run["player"] == player:
                cells[int(run["chapter"]), int(run["level"])].append(run)
        chapters = sorted({chapter for chapter, _level in cells})
        levels = sorted({level for _chapter, level in cells})
        fewest = min(map(len, cells.values()))
        print(f"\n== {player}: runs won / hearts lost per room, {fewest} runs or more in every field")
        print("            " + "".join(f"level {level:<9}" for level in levels))
        for chapter in chapters:
            row = ""
            for level in levels:
                own = cells.get((chapter, level), [])
                rooms = sum(len(run["rooms"]) for run in own)
                row += f"{mean(run['outcome'] == 'won' for run in own):4.0%} /{sum(map(lost, own)) / max(1, rooms):5.2f}   "
            print(f"chapter {chapter}  {row}")
        tell_bands(player, cells, chapters, levels)
        print(f"Chance alone moves a share won by up to {SURE * math.sqrt(0.25 / fewest):.0%} (nine times in ten).")
        tell_steps("from level to level", {
            f"chapter {chapter}: level {a} to {b}": step_between(cells[chapter, a], cells[chapter, b])
            for chapter in chapters for a, b in zip(levels, levels[1:]) if cells[chapter, a] and cells[chapter, b]})
        tell_steps("from chapter to chapter", {
            f"level {level}: chapter {a} to {b}": step_between(cells[a, level], cells[b, level])
            for level in levels for a, b in zip(chapters, chapters[1:]) if cells[a, level] and cells[b, level]})
        # All levels or all chapters together say more than a single field.
        tell_steps("all levels together", {
            f"chapter {a} to {b}": step_between(
                [run for level in levels for run in cells[a, level]], [run for level in levels for run in cells[b, level]])
            for a, b in zip(chapters, chapters[1:])})
        tell_steps("all chapters together", {
            f"level {a} to {b}": step_between(
                [run for chapter in chapters for run in cells[chapter, a]],
                [run for chapter in chapters for run in cells[chapter, b]])
            for a, b in zip(levels, levels[1:])})


def tell_career(runs):
    longest = streak = darkest = dark = 0
    print(f"\n== {runs[0]['player']}, {len(runs)} runs, {sum(run['outcome'] == 'won' for run in runs)} won, "
          f"{sum(run['seconds'] for run in runs) / 3600:.1f} hours of play")
    for run in runs:
        streak = 0 if run["opened"] else streak + 1
        longest = max(longest, streak)
        dark = 0 if run["opened"] or run.get("lit") else dark + 1
        darkest = max(darkest, dark)
        end = "won" if run["outcome"] == "won" else f"{run['outcome']} in {run['died_in']} by {run['slain_by']}"
        print(f"{run['run']:3.0f}  chapter {run['chapter']:.0f} level {run['level']:.0f}  {run['sword']:<9}"
              f"{run['seconds'] / 60:5.1f} min  {end:<36} {', '.join(run['opened']) or '-'}"
              + (f"  | lit {', '.join(run['lit'])}" if run.get("lit") else ""))
    print("\nfirst won:    ", ", ".join(
        f"{run['chapter']:.0f}-{run['level']:.0f} after {run['run']:.0f}" for run in runs if run["outcome"] == "won"))
    print(f"longest streak without anything new: {longest} runs, and without a candle either: {darkest}")
    since, tries = {}, []
    for run in runs:
        place = f"{run['chapter']:.0f}-{run['level']:.0f}"
        since[place] = since.get(place, 0) + 1
        if run["outcome"] == "won":
            tries.append(f"{place} {since[place]}")
    print("runs needed for each level:", ", ".join(tries))
    print(f"runs that opened something: {mean(bool(run['opened']) for run in runs):.0%}")


def matrix_jobs(options, is_grid, seeds=None):
    """The jobs, and which equipment is open to them."""
    chosen = {"players": "average", "chapters": "1-4", "levels": "1-5" if is_grid else "1,3,5",
              "swords": "dawn" if is_grid else "dawn,hammer", "seeds": seeds or ("1-24" if is_grid else "1-4"), "gear": "same"}
    for option in options:
        key, _, value = option.partition("=")
        if key not in chosen:
            sys.exit(f"unknown option {key}: use {', '.join(chosen)}")
        chosen[key] = value
    if chosen["gear"] not in ("same", "earned"):
        sys.exit("gear is same or earned")
    return [f"{player}:{chapter}:{level}:{sword}:{seed}"
            for seed in numbers(chosen["seeds"]) for player in chosen["players"].split(",")
            for chapter in numbers(chosen["chapters"]) for level in numbers(chosen["levels"])
            for sword in chosen["swords"].split(",")], chosen["gear"]


def main():
    mode, rest = sys.argv[1], sys.argv[2:]
    began = time.time()
    if mode == "report":
        runs = [json.loads(line) for line in pathlib.Path(rest[0]).read_text().splitlines()]
        if len(rest) > 1 and rest[1] == "grid":
            tell_grid(runs)
        elif "opened" in runs[0]:
            by_career = collections.defaultdict(list)
            for run in runs:
                by_career[run["process"]].append(run)
            for own in by_career.values():
                tell_career(own)
        else:
            tell_runs(runs)
        return
    if mode in ("career", "stuck"):
        if mode == "stuck":
            jobs, _gear = matrix_jobs(["swords=dawn"] + rest, True, "1-6")
            careers = ["{0}:{4}:12:{1}:{2}".format(*job.split(":")) for job in jobs]
        else:
            careers = [":".join((career.split(":") + ["40"])[:3]) for career in rest]
        starts = [("career_" + career.replace(":", "_"), {"CAREER": career},
                   60 + int(career.split(":")[2]) * SECONDS_A_RUN) for career in careers]
        runs, errors = wait_for(starts)
        warn_of_errors(errors)
        by_career = collections.defaultdict(list)
        for run in runs:
            by_career[run["process"]].append(run)
        if mode == "stuck":
            tell_stuck(by_career.values())
        for own in by_career.values() if mode == "career" else []:
            tell_career(own)
        tell_trouble(runs, errors)
    elif mode in ("matrix", "grid", "run"):
        jobs, gear = (rest, "earned") if mode == "run" else matrix_jobs(rest, mode == "grid")
        packs = [jobs[i::AT_ONCE * 3] for i in range(AT_ONCE * 3)]
        starts = [(f"pack_{i}", {"JOBS": " ".join(pack), "GEAR": gear}, 60 + len(pack) * SECONDS_A_RUN)
                  for i, pack in enumerate(packs) if pack]
        runs, errors = wait_for(starts)
        warn_of_errors(errors)
        if mode == "run":
            for run in runs:
                print("{player}:{chapter}:{level}:{sword}:{seed} {outcome} in {died_in} {layout} by {slain_by}".format(**run),
                      f"{run['seconds']:.0f} s, gold {run['gold']:.0f}, spent {run['spent']:.0f}, "
                      f"items {run['items']}, boons {run['boons']}")
                for room in run["rooms"]:
                    print(f"   room {room['number']:.0f}: {room['seconds']:.0f} s, lost {room['lost']}")
        elif runs and mode == "grid":
            tell_grid(runs)
        elif runs:
            tell_runs(runs)
        tell_trouble(runs, errors, len(jobs))
    else:
        sys.exit(f"unknown mode {mode}")
    RESULTS.write_text("".join(json.dumps(run) + "\n" for run in runs))
    print(f"\n{len(runs)} runs in {time.time() - began:.0f} s, all of them in {RESULTS}")


main()
