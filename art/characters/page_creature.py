"""Wet pages that got up and walk: an open book for a back, a folded beak, and claws of torn paper. Never alone."""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403

SIDES = {"L": 1, "R": -1}
RUN_FRAMES = 22
# The rules strike after 18 frames.
STRIKE, LENGTH = 18, 40

chance = random.Random(7)


def skeleton():
    bones = {
        "root": (None, (0, 0, 0), (0, 0, 0.15)),
        "pelvis": ("root", (0, 0.06, 0.29), (0, 0.03, 0.36)),
        "spine": ("pelvis", (0, 0.04, 0.34), (0, 0.0, 0.44)),
        "chest": ("spine", (0, 0.0, 0.44), (0, -0.06, 0.55)),
        "head": ("chest", (0, -0.08, 0.56), (0, -0.28, 0.58)),
        "jaw": ("head", (0, -0.16, 0.525), (0, -0.32, 0.49)),
    }
    for s, k in SIDES.items():
        bones |= {
            f"cover.{s}": ("spine", (0, 0.13, 0.46), (0.3 * k, 0.13, 0.5)),
            f"arm.{s}": ("chest", (0.09 * k, -0.06, 0.47), (0.22 * k, -0.13, 0.36)),
            f"claw.{s}": (f"arm.{s}", (0.22 * k, -0.13, 0.36), (0.24 * k, -0.28, 0.2)),
            f"leg.{s}": ("pelvis", (0.075 * k, 0.05, 0.29), (0.13 * k, -0.03, 0.17)),
            f"foot.{s}": (f"leg.{s}", (0.13 * k, -0.03, 0.17), (0.13 * k, 0.03, 0.02)),
        }
    return Rig(bones)


def leaf(k, degrees, wide, low, high, curl, colour="paper", torn=0.05, lines=3, thick=0.007):
    """A page that is bound in the back. 0 degrees points behind, 90 to the side, 180 ahead."""
    tears = [chance.uniform(0, torn) for _ in range(5)]

    def shape(u, v):
        a = math.radians(degrees + curl * u * u)
        reach = u * (wide - tears[round(v * 4)] * (u > 0.99))
        z = mix(low, high, v)
        return k * (0.012 + reach * math.sin(a)), 0.15 - 0.14 * (z - 0.26) + reach * math.cos(a), z + 0.09 * u * u * (v - 0.2)

    def share(place):
        out = ease(math.hypot(place.x, place.y - 0.12) / 0.13)
        return {"spine": 1 - out, f"cover.{'L' if k > 0 else 'R'}": out}

    weigh(sheet(colour, shape, 3, 4, thick), share)
    for i in range(lines):
        v, begin, end = 0.76 - 0.2 * i, 0.22, chance.uniform(0.72, 0.88)
        # A line breaks where the page does, or it would sink into it.
        line = lambda u, w, v=v, stops=(begin, 1 / 3, 2 / 3, end): shape(stops[round(u * 3)], v + 0.05 * (w - 0.5))
        weigh(sheet("ink", line, 3, 1, thick * 1.8), share)


def book():
    for s, k in SIDES.items():
        leaf(k, 74, 0.33, 0.25, 0.7, 6, "book_green", 0, 0, 0.018)
        leaf(k, 88, 0.31, 0.27, 0.69, 26, lines=3)
        leaf(k, 110, 0.27, 0.29, 0.66, 40, lines=2)
        on(f"cover.{s}")
        for z in (0.285, 0.71):
            a = math.radians(79)
            box("dead_gold", (k * 0.315 * math.sin(a), 0.105 + 0.31 * math.cos(a), z), (0.06, 0.034, 0.055), (0, 0, k * 0.2), 0)
    on("spine")
    tube("book_green", (0, 0.155, 0.25), (0, 0.095, 0.7), 0.034, 0.034, 6)
    for z in (0.32, 0.46, 0.6):
        ring("dead_gold", (0, 0.146 - 0.133 * (z - 0.25), z), 0.034, 0.008, (0.13, 0, 0), n=6, sides=3)


def crumpled(colour, at, size, n, amount):
    part = ball(colour, at, size, n=n)
    for vertex in part.data.vertices:
        vertex.co += Vector([chance.uniform(-amount, amount) for _ in range(3)])
    for polygon in part.data.polygons:
        polygon.use_smooth = False
    return part


def folded(colour, begin, end, wide, tip, side, crease=0.03, thick=0.009):
    """A strip of paper with one sharp fold along its middle."""
    begin, end, side = Vector(begin), Vector(end), Vector(side).normalized()
    out = (end - begin).cross(side).normalized()

    def shape(u, v):
        half = mix(wide, tip, v)
        return begin.lerp(end, v) + side * (u - 0.5) * 2 * half + out * crease * (1 - abs(u - 0.5) * 2) * (1 - 0.5 * v)

    return sheet(colour, shape, 2, 2, thick)


def body():
    on("pelvis")
    crumpled("page", (0, 0.05, 0.3), (0.095, 0.085, 0.075), 7, 0.012)
    on("chest")
    crumpled("paper", (0, -0.01, 0.45), (0.115, 0.1, 0.12), 8, 0.016)
    # A bib of torn strips, stained where the ink ran down.
    for x, long in ((-0.06, 0.13), (0.0, 0.2), (0.06, 0.15)):
        folded("page" if x else "paper", (x, -0.105, 0.47), (x * 1.3, -0.12, 0.47 - long), 0.034, 0.008, (1, 0, 0), 0.012)
    ball("ink", (0.02, -0.112, 0.44), (0.03, 0.014, 0.045), n=5)
    for s, k in SIDES.items():
        on(f"arm.{s}")
        folded("paper", (0.08 * k, -0.05, 0.49), (0.225 * k, -0.13, 0.36), 0.045, 0.028, (0, 1, 0.5), 0.03 * k)
        on(f"claw.{s}")
        wrist = Vector((0.235 * k, -0.23, 0.255))
        folded("page", (0.22 * k, -0.12, 0.375), wrist, 0.032, 0.036, (1, 0, 0), 0.026)
        for i in (-1, 0, 1):
            way = Vector((0.045 * i + 0.01 * k, -0.075, -0.115 + 0.02 * abs(i)))
            root = wrist + Vector((0.022 * i, 0.012, 0.012))
            lathe("paper", [(0.017, 0), (0.0145, 0.07)], root, way.to_track_quat("Z", "Y").to_euler(), n=4, sharp=5)
            lathe("ink", [(0.015, 0.068), (0.0005, 0.155)], root, way.to_track_quat("Z", "Y").to_euler(), n=4, sharp=5)
        on(f"leg.{s}")
        folded("paper", (0.07 * k, 0.06, 0.31), (0.13 * k, -0.035, 0.165), 0.05, 0.026, (0.3, 1, 0), 0.03 * k)
        on(f"foot.{s}")
        folded("page", (0.13 * k, -0.04, 0.18), (0.13 * k, 0.025, 0.035), 0.028, 0.02, (1, 0, 0), 0.02)
        for i in (-1, 0, 1):
            way = Vector((0.4 * i, -1, -0.06))
            lathe("ink", [(0.018, 0), (0.0005, 0.11 - 0.02 * abs(i))], (0.13 * k, 0.02, 0.022), way.to_track_quat("Z", "Y").to_euler(), n=4, sharp=5)


def head():
    on("head")
    crown, tip = (0, -0.1, 0.70), (0, -0.47, 0.50)
    left, right, under, nape = (0.1, -0.17, 0.585), (-0.1, -0.17, 0.585), (0, -0.19, 0.53), (0, -0.05, 0.6)
    brow = (0, -0.235, 0.665)
    faces = [(0, 5, 2), (0, 3, 5), (5, 1, 2), (5, 3, 1), (1, 4, 2), (1, 3, 4), (0, 2, 6), (0, 6, 3), (2, 4, 6), (3, 6, 4)]
    mesh("paper", [crown, tip, left, right, under, brow, nape], faces, sharp=5)
    lathe("ink", [(0.02, 0), (0.0005, 0.075)], (0, -0.435, 0.523), Vector((0, -0.84, -0.6)).to_track_quat("Z", "Y").to_euler(), n=4, sharp=5)
    for k in (-1, 1):
        # Two dog-ears stand up where a corner was folded over.
        folded("paper", (0.05 * k, -0.11, 0.655), (0.115 * k, -0.01, 0.82), 0.05, 0.004, (0.8, -0.5 * k, 0), 0.022)
        folded("ink", (0.054 * k, -0.118, 0.67), (0.105 * k, -0.032, 0.785), 0.026, 0.003, (0.8, -0.5 * k, 0), 0.022, 0.012)
        ball("ink", (0.052 * k, -0.226, 0.618), (0.034, 0.042, 0.03), (0.3, 0, 0.5 * k), n=6)
        ball("eye_drowned", (0.064 * k, -0.247, 0.625), (0.02, 0.022, 0.018), n=6)
    on("jaw")
    folded("page", (0, -0.17, 0.53), (0, -0.4, 0.465), 0.062, 0.006, (1, 0, 0), 0.024)
    for y, long in ((-0.36, 0.07), (-0.27, 0.045)):
        lathe("ink", [(0.0005, 0.03), (0.009, 0), (0.012, -long * 0.8), (0.0005, -long)], (0, y, 0.472), n=5)


def covers(rig, open_, flutter=0.0):
    """Positive opens the book wide, negative shuts it around the body."""
    for s, k in SIDES.items():
        rig.turn(f"cover.{s}", z=k * (open_ + flutter * k * 0.5), y=-k * 0.25 * open_)


def crawl(rig, breath=0.0):
    rig.turn("chest", x=2 + 3 * breath)


def idle(rig, p):
    breath, twitch = math.sin(2 * PI * p), math.sin(6 * PI * p)
    crawl(rig, breath)
    rig.moved["pelvis"] = (0, 0, 0.008 * breath)
    rig.turn("head", x=5 * breath, y=9 * math.sin(2 * PI * p + 0.8), z=10 * math.sin(2 * PI * p))
    rig.turn("jaw", x=7 + 5 * twitch)
    covers(rig, 5 * breath, 3 * twitch)
    for s, k in SIDES.items():
        rig.turn(f"arm.{s}", x=-5 * breath, y=-4 * k * breath)
        rig.turn(f"claw.{s}", x=-6 + 7 * math.sin(2 * PI * p + k))


def run(rig, p):
    """It scuttles bent low, and the covers clap like wings."""
    a = 2 * PI * p
    swing = math.sin(a)
    rig.moved["pelvis"] = (0, 0, 0.012 + 0.032 * abs(math.cos(a)))
    rig.turn("pelvis", x=12, y=8 * swing, z=7 * swing)
    rig.turn("chest", x=16, z=-12 * swing)
    rig.turn("head", x=-20 + 6 * math.cos(2 * a), y=-8 * swing)
    rig.turn("jaw", x=14 + 8 * math.cos(2 * a))
    covers(rig, 4 + 17 * math.cos(2 * a + 0.6))
    for s, k in SIDES.items():
        rig.turn(f"arm.{s}", x=-22 + 42 * swing * k, y=-12 * k)
        rig.turn(f"claw.{s}", x=-22 + 24 * math.sin(a * 1 + 0.7) * k)
        rig.turn(f"leg.{s}", x=-8 - 50 * swing * k)
        rig.turn(f"foot.{s}", x=6 + 34 * math.cos(a) * k)


def attack(rig, p):
    """It rears up with the book wide open, then comes down beak and claws together."""
    t = p * LENGTH
    up = ease(t / 11)
    hit = ease((t - STRIKE + 5) / 5)
    rest = ease((t - STRIKE - 6) / (LENGTH - STRIKE - 6))
    cocked, struck = up * (1 - hit), hit * (1 - rest)
    shiver = math.sin(t * 2.4) * cocked
    rig.moved["pelvis"] = (0, 0.09 * cocked - 0.2 * struck, 0.05 * cocked - 0.035 * struck)
    rig.turn("pelvis", x=-16 * cocked + 12 * struck)
    rig.turn("spine", x=-14 * cocked + 11 * struck)
    rig.turn("chest", x=2 - 12 * cocked + 11 * struck)
    rig.turn("head", x=14 * cocked - 14 * struck, y=4 * shiver)
    rig.turn("jaw", x=34 * cocked + 6 * struck)
    covers(rig, 34 * cocked - 26 * struck, 5 * shiver)
    for s, k in SIDES.items():
        rig.turn(f"arm.{s}", x=-104 * cocked - 42 * struck, y=-34 * k * cocked, z=-26 * k * struck)
        rig.turn(f"claw.{s}", x=-42 * cocked + 8 * struck, y=-14 * k * cocked)
        rig.turn(f"leg.{s}", x=16 * cocked + (-52 if k > 0 else 34) * struck)
        rig.turn(f"foot.{s}", x=2 * cocked + (36 if k > 0 else 14) * struck)


def hurt(rig, p):
    hit = math.sin(PI * min(1, p + 0.25))
    rig.moved["pelvis"] = (0, 0.07 * hit, 0.02 * hit)
    rig.turn("spine", x=-20 * hit, z=14 * hit)
    rig.turn("chest", x=2 - 12 * hit)
    rig.turn("head", x=-22 * hit, z=-18 * hit)
    rig.turn("jaw", x=30 * hit)
    covers(rig, 40 * hit)
    for s, k in SIDES.items():
        rig.turn(f"arm.{s}", x=-40 * hit, y=-30 * k * hit)


start()
rig = skeleton()
for part in (book, body, head):
    part()
for name, frames, pose, loops, every in (
    ("idle", 80, idle, True, 4), ("run", RUN_FRAMES, run, True, 1), ("attack", LENGTH, attack, False, 1), ("hurt", 14, hurt, False, 1),
):
    rig.clip(name, frames, lambda p, pose=pose: pose(rig, p), loops, every)
finish("page_creature", rig)
