"""Sums up run diaries. Started by diary.sh, which explains it."""
import collections
import json
import pathlib
import sys


def read(paths):
    runs = []
    for path in paths:
        if not pathlib.Path(path).exists():
            print(f"no diary yet: {path}")
            continue
        for line in pathlib.Path(path).read_text().splitlines():
            try:
                runs.append(json.loads(line))
            except ValueError:
                print(f"skipped a broken line in {path}")
    return runs


def lost_in(room):
    return sum(room["hearts_lost"].values())


def most(tallies, count=5):
    return ", ".join(f"{name} {number:g}" for name, number in tallies.most_common(count)) or "nothing"


def sum_up(name, runs):
    outcomes = collections.Counter(run["outcome"] for run in runs)
    print(f"\n== {name}: {len(runs)} runs, " + ", ".join(f"{k} {v}" for k, v in outcomes.items()))
    print("sword        runs   won  hearts lost per room  seconds per room")
    for sword in sorted({run["sword"] for run in runs}):
        own = [run for run in runs if run["sword"] == sword]
        rooms = [room for run in own for room in run["rooms"]]
        won = sum(run["outcome"] == "won" for run in own)
        print(f"{sword:<12}{len(own):5}{won:6}{sum(map(lost_in, rooms)) / max(1, len(rooms)):22.1f}"
              f"{sum(room['seconds'] for room in rooms) / max(1, len(rooms)):18.0f}")
    thieves, places, halls, visits = (collections.Counter() for _ in range(4))
    for run in runs:
        for room in run["rooms"]:
            thieves.update(room["hearts_lost"])
            halls[room["layout"]] += lost_in(room)
            visits[room["layout"]] += 1
        if run["outcome"] == "died":
            last = run["rooms"][-1]
            places["boss" if last["is_boss"] else f"room {last['number']}"] += 1
    print(f"critical blows a run:  {sum(run.get('criticals', 0) for run in runs) / len(runs):.0f}")
    print("died in:             ", most(places))
    print("died by:             ", most(collections.Counter(
        run["slain_by"] for run in runs if run["outcome"] == "died")))
    print("took most hearts:    ", most(thieves))
    print("hearts lost per visit:", most(collections.Counter(
        {hall: round(halls[hall] / visits[hall], 1) for hall in halls})))


def main():
    runs = read(sys.argv[1:])
    groups = collections.defaultdict(list)
    for run in runs:
        groups[run["chapter"], run.get("level", 1)].append(run)
    for (chapter, level), own in sorted(groups.items()):
        sum_up(f"{chapter}, level {level}", own)


main()
